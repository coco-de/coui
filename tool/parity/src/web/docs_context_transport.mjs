// Artifact progress is independent of the already-completed actual source read.
// The caller supplies the existing atomic JSON writer; no browser is accessed.
export async function persistDocsContextRead(packet, paths, writeJSON) {
  const write = async (path, value) => {
    try {
      await writeJSON(path, value);
      return {status:'written'};
    } catch (error) {
      return {status:'writeFailed',error:{name:error?.name||'Error',code:error?.code||null,message:String(error?.message||error)}};
    }
  };
  const source = await write(paths.source, {
    schemaVersion:1,requestValueSha256:packet.requestValueSha256,
    sourceRecord:packet.sourceRecord,
  });
  const context = await write(paths.context, packet);
  return {source,context};
}
