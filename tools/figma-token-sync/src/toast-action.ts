// The action a Toast shows by default on the canvas: the `Button` the component
// recommends (#332). The caller's widget decides in code, so the slot's swap
// takes any component. Shared by the set's builder and its state examples.

export const kToastActionAxes = {
  Variant: 'tonal',
  Size: 'sm',
  State: 'enabled',
  Shape: 'rectangle',
} as const;

export const kToastActionLabel = '되돌리기';
