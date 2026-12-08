const fs = await import('node:fs/promises');
const { createHash } = await import('node:crypto');
const coreURL = new URL('__WORKER_CORE_URI__');
const coreStat = await fs.lstat(coreURL);
const coreBytes = await fs.readFile(coreURL);
if (!coreStat.isFile() || coreStat.isSymbolicLink() ||
    createHash('sha256').update(coreBytes).digest('hex') !== '__WORKER_CORE_SHA__') {
  throw new Error('PINNED_PACKET_WORKER_CORE_CHANGED');
}
const { runDocsSurfacePacketWorker } = await import(coreURL.href);
await runDocsSurfacePacketWorker(__INSTRUCTIONS__, 'variantRowSurface', { taskSpace });
