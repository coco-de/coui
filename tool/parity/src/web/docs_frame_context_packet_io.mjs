import { createSurfacePacketWriter, SurfacePacketIOError } from './docs_surface_packet_io_core.mjs';

export class FrameContextPacketIOError extends SurfacePacketIOError {
  constructor(message, details) {
    super(message, details);
    this.name = 'FrameContextPacketIOError';
  }
}

// The legacy public adapter keeps its exact signature, quantity and error type.
export async function createFrameContextPacketWriter({ outputDirectory, protectedPaths, roster }) {
  return createSurfacePacketWriter({ outputDirectory, protectedPaths, roster }, {
    quantity: 'docs-frame-context-packet-io-v1-unpaired',
    ErrorType: FrameContextPacketIOError,
    errorMessage: 'Frame-context packet has explicit read/publication failure.',
  });
}
