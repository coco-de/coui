import { createSurfacePacketWriter, SurfacePacketIOError } from './docs_surface_packet_io_core.mjs';

export class VariantRowSurfacePacketIOError extends SurfacePacketIOError {}

export async function createVariantRowSurfacePacketWriter({ outputDirectory, protectedPaths, roster }) {
  return createSurfacePacketWriter({ outputDirectory, protectedPaths, roster }, {
    quantity: 'docs-original-variant-row-surface-packet-io-v1-unpaired',
    ErrorType: VariantRowSurfacePacketIOError,
    errorMessage: 'Variant-row packet has explicit read/publication failure.',
  });
}
