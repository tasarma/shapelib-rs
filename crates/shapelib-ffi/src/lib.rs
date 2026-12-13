//! C ABI layer. Every `unsafe` block needs a `// SAFETY:` comment.
#[unsafe(no_mangle)]
pub extern "C" fn shapelib_rust_linked() {}
