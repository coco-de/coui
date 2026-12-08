"""Real filesystem and Darwin peer contracts for the Native Root parent.

These are operator unit tests, not a Flutter producer or external live-source
qualification. Darwin cases use real separate processes and public LOCAL_PEERPID;
there is no mocked getsockopt/PID/PGID/SID or alternative production launcher.
Root must reconcile every emitted exact resource claim after an interrupted run.
"""

import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys
import time
import unittest
import uuid

from tool.parity.src.source.native_docs_live_source_parent import (
    Deadline, Failure, Journal, NAMESPACE, PinnedFile, Scope, Wire, admit_peer,
    decode, encoded, framework_eof, process_identity, retain_pending, roster,
    require_disjoint_output,
)


class OwnedResources(unittest.TestCase):
    def setUp(self):
        self.root = Path("/tmp") / f"cns-test-{os.getpid()}-{uuid.uuid4().hex[:12]}"
        print(json.dumps(dict(kind="Native-parent-unit-resource-claim",
                              path=str(self.root), ownerPID=os.getpid(),
                              soleReclaimOwner="Root")), flush=True)
        self.root.mkdir(mode=0o700)
        self.identity = self.root.stat()
        self.journals = []
        self.sockets = []
        self.children = []

    def tearDown(self):
        for child in self.children:
            if child.poll() is None:
                child.terminate()
            child.wait(timeout=5)
        for selected in self.sockets:
            selected.close()
        for selected in self.journals:
            selected.close()
        current = self.root.lstat()
        self.assertEqual((current.st_dev, current.st_ino),
                         (self.identity.st_dev, self.identity.st_ino))
        self.assertFalse(self.root.is_symlink())
        shutil.rmtree(self.root)  # Exact owned unit root only, no prefix sweep.
        print(json.dumps(dict(kind="Native-parent-unit-resource-closed",
                              path=str(self.root), directoryAbsent=not self.root.exists(),
                              ownerPID=os.getpid())), flush=True)

    def journal(self):
        selected = Journal(self.root / f"journal-{len(self.journals)}")
        self.journals.append(selected)
        return selected

    def wire(self, maximum=65536):
        left, right = socket.socketpair()
        self.sockets += [left, right]
        deadline = Deadline(int(time.time() * 1000) + 10000, 5000)
        return Wire(left, self.journal(), deadline, "unit-data-not-authority", maximum), right


class FileAndWireTests(OwnedResources):
    def test_real_config_parent_guard_requires_control_as_disjoint_sibling(self):
        journal = self.journal()
        controls = Journal(journal.path / "control")
        self.journals.append(controls)
        old_ref = journal.publish("old-root-config.json", b"old overlapping layout")
        new_ref = controls.publish("root-config.json", b"new disjoint layout")
        producer = journal.path / "producer"
        source = self.root / "source"
        source.mkdir()
        with self.assertRaises(Failure):
            require_disjoint_output(producer, [Path(old_ref["path"]).parent, source])
        self.assertFalse(producer.exists())
        require_disjoint_output(producer, [Path(new_ref["path"]).parent, source])
        self.assertEqual(Path(new_ref["path"]).parent, controls.path)
        alias = self.root / "root-output-alias"
        alias.symlink_to(journal.path, target_is_directory=True)
        with self.assertRaises(Failure):
            require_disjoint_output(producer, [alias, source])

    def test_real_exclusive_publication_preserves_existing_bytes(self):
        journal = self.journal()
        selected = journal.publish("accepted.json", b"keep accepted history")
        with self.assertRaises(FileExistsError):
            journal.publish("accepted.json", b"replacement forbidden")
        self.assertEqual(PinnedFile.read(Path(selected["path"])).raw,
                         b"keep accepted history")

    def test_real_pinned_file_restore_cannot_restore_acquisition_identity(self):
        path = self.root / "input.json"
        path.write_bytes(b"original")
        selected = PinnedFile.read(path)
        time.sleep(0.002)
        path.write_bytes(b"changed")
        path.write_bytes(b"original")
        with self.assertRaises(Failure):
            selected.require_current()

    def test_real_symlink_cannot_replace_pinned_leaf(self):
        source = self.root / "real.json"
        source.write_bytes(b"original")
        alias = self.root / "alias.json"
        alias.symlink_to(source)
        with self.assertRaises(Failure):
            PinnedFile.read(alias)

    def test_real_output_directory_replacement_is_rejected(self):
        journal = self.journal()
        journal.path.rename(self.root / "retained-original-directory")
        journal.path.mkdir()
        with self.assertRaises(Failure):
            journal.publish("next.json", b"must not enter replacement")

    def test_source_literal_survives_a_later_context_failure(self):
        journal = self.journal()
        literal = '{"historical":"SYNTHETIC unit source, not a live read"}'
        event = dict(event="pending", originalKey="unit-original", slot=37,
                     payload=dict(sourceLiteral=literal, sourceAuthenticated=False,
                                  pairEligible=False, contextFailure="actual later failure"))
        with self.assertRaises(Failure):
            retain_pending(journal, event,
                           dict(originalKey="unit-original", slot=37))
        self.assertEqual((journal.path / "source-037.json").read_bytes(),
                         literal.encode("utf-8"))

    def test_duplicate_fields_fail_after_exact_wire_retention(self):
        wire, peer = self.wire()
        raw = b'{"namespace":"first","namespace":"second"}\n'
        peer.sendall(raw)
        with self.assertRaises(Failure):
            wire.receive()
        self.assertEqual((wire.journal.path / "wire-000000.bin").read_bytes(), raw)
        self.assertEqual(wire.last_raw, raw)

    def test_complete_frame_bound_does_not_discard_following_frame(self):
        event = dict(namespace=NAMESPACE, event="opened", runId="unit-data-not-authority",
                     originalKey=None, slot=None, payload={})
        raw = encoded(event)
        wire, peer = self.wire(maximum=len(raw))
        peer.sendall(raw + raw)
        self.assertEqual(wire.receive()[0], event)
        self.assertEqual(wire.receive()[0], event)
        self.assertEqual((wire.journal.path / "wire-000001.bin").read_bytes(), raw)

    def test_accept_is_not_sent_after_real_intent_storage_failure(self):
        wire, peer = self.wire()
        wire.journal.publish("command-000000.json", b"existing journal")
        with self.assertRaises(FileExistsError):
            wire.send("accept", dict(originalKey="unit", slot=37))
        peer.settimeout(0.05)
        with self.assertRaises(socket.timeout):
            peer.recv(1)

    def test_close_reaches_actual_socket_when_its_journal_fails(self):
        wire, peer = self.wire()
        wire.journal.publish("command-000000.json", b"existing journal")
        with self.assertRaises(FileExistsError):
            wire.send("close")
        value = decode(peer.recv(65536))
        self.assertEqual(value, dict(namespace=NAMESPACE, operation="close",
                                    runId="unit-data-not-authority",
                                    originalKey=None, slot=None))
        self.assertTrue(wire.close_attempted)
        self.assertEqual((wire.journal.path / "command-000000.json").read_bytes(),
                         b"existing journal")

    def test_full_roster_keeps_original_ordinal_and_rejects_partial(self):
        entries = [dict(key=f"original-{index}") for index in range(70)]
        cases = [dict(key=entry["key"], originalDescriptor=entry,
                      supportsBody=index == 37) for index, entry in enumerate(entries)]
        book = dict(cases=cases, originalRequestBook=dict(
            requests=[dict(descriptor=entry) for entry in entries]))
        selected = roster(dict(entries=entries), book)
        self.assertEqual([row["slot"] for row in selected if row["supported"]], [37])
        with self.assertRaises(Failure):
            roster(dict(entries=entries[:-1]), book)

    def test_successful_reporter_done_does_not_hide_an_earlier_error(self):
        with self.assertRaises(Failure):
            framework_eof(encoded(dict(type="error", error="earlier failure")) +
                          encoded(dict(type="done", success=True)))

    def reporter_events(self):
        # Schema-faithful package:test layout: hidden belongs to testDone.
        return [dict(type="testStart", test=dict(id=1, name="loading producer")),
                dict(type="testDone", testID=1, result="success", skipped=False, hidden=True),
                dict(type="testStart", test=dict(id=2, name="whole original Native roster")),
                dict(type="testDone", testID=2, result="success", skipped=False, hidden=False),
                dict(type="done", success=True)]

    def test_real_reporter_layout_joins_hidden_completions_to_their_starts(self):
        result = framework_eof(b"".join(encoded(row) for row in self.reporter_events()))
        self.assertEqual(result["frameworkDriverTests"], 1)

    def test_hidden_loading_success_is_not_a_real_driver_completion(self):
        rows = self.reporter_events()
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows[:2] + rows[-1:]))

    def test_start_hidden_cannot_replace_a_missing_completion_hidden_field(self):
        rows = self.reporter_events()
        rows[2]["test"]["hidden"] = False
        del rows[3]["hidden"]
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows))

    def test_two_visible_driver_completions_are_rejected(self):
        rows = self.reporter_events()
        rows[1]["hidden"] = False
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows))

    def test_started_but_unfinished_driver_cannot_hide_behind_global_done(self):
        rows = self.reporter_events()
        del rows[3]
        with self.assertRaises(Failure):
            framework_eof(b"".join(encoded(row) for row in rows))

    def test_late_first_close_cannot_extend_the_absolute_cleanup_ceiling(self):
        selected = Deadline(int(time.time() * 1000) + 50, 20)
        time.sleep(0.15)
        with self.assertRaises(Failure):
            selected.remaining(cleanup=True)


@unittest.skipUnless(sys.platform == "darwin", "Actual Darwin LOCAL_PEERPID tests")
class ActualDarwinPeerTests(OwnedResources):
    def listener(self):
        address = self.root / "peer.sock"
        listener = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        listener.bind(str(address))
        listener.listen(1)
        listener.settimeout(5)
        self.sockets.append(listener)
        return listener, address

    def client(self, address, new_session=False):
        script = ("import os,socket,sys,time; s=socket.socket(socket.AF_UNIX); "
                  "s.connect(sys.argv[1]); s.sendall(b'{\\\"nominatedPID\\\":1}\\n'); "
                  "time.sleep(10)")
        child = subprocess.Popen([sys.executable, "-c", script, str(address)],
                                 start_new_session=new_session)
        self.children.append(child)
        return child

    def unit_scope(self):
        # Synthetic unit selection, with actual OS values; production capture()
        # additionally requires the real canonical JOB_DIR process ledger.
        return Scope(os.getpid(), os.getpgid(0), os.getsid(0), os.getpid(),
                     process_identity(os.getpid())[1], str(self.root))

    def test_public_syscall_uses_actual_child_not_wire_pid_nomination(self):
        listener, address = self.listener()
        child = self.client(address)
        connection, _ = listener.accept()
        self.sockets.append(connection)
        actual = admit_peer(connection, self.unit_scope(), child)
        self.assertEqual(actual["peerPID"], child.pid)
        self.assertEqual(decode(connection.recv(65536)), dict(nominatedPID=1))

    def test_actual_foreign_session_is_rejected_before_open(self):
        listener, address = self.listener()
        child = self.client(address, new_session=True)
        connection, _ = listener.accept()
        self.sockets.append(connection)
        with self.assertRaisesRegex(Failure, "outside the owned"):
            admit_peer(connection, self.unit_scope(), child)

    def test_actual_same_scope_peer_with_wrong_launch_ancestor_is_rejected(self):
        listener, address = self.listener()
        self.client(address)
        unrelated = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(10)"])
        self.children.append(unrelated)
        connection, _ = listener.accept()
        self.sockets.append(connection)
        with self.assertRaises(Failure):
            admit_peer(connection, self.unit_scope(), unrelated)


if __name__ == "__main__":
    unittest.main()
