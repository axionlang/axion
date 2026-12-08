//! Rounded corners (rwl's `features/effects/rounded_corners.rs`: its shaders and its two
//! elements, unchanged): a window's texture clipped to a rounded rectangle, a border drawn as a
//! rounded ring. The builders are axrwl's own (`scene.rs`).

#![allow(
    clippy::wildcard_imports,
    clippy::missing_panics_doc,
    clippy::exhaustive_enums,
)]

use smithay::backend::allocator::Fourcc;
use smithay::backend::renderer::element::memory::{
    MemoryRenderBuffer, MemoryRenderBufferRenderElement,
};
use smithay::backend::renderer::element::{Element, Id, Kind, RenderElement, UnderlyingStorage};
use smithay::backend::renderer::gles::{
    GlesError, GlesFrame, GlesRenderer, GlesTexProgram, Uniform, UniformName, UniformType,
};
use smithay::backend::renderer::utils::{CommitCounter, DamageSet, OpaqueRegions};
use smithay::utils::{
    Buffer as BufferCoords, Physical, Rectangle, Scale, Transform,
};
use smithay::utils::user_data::UserDataMap;


// ─── GLSL shader sources ──────────────────────────────────────────────────────

const ROUNDED_CORNER_FRAG: &str = r"
//_DEFINES_
#if defined(EXTERNAL)
#extension GL_OES_EGL_image_external : require
#endif
precision highp float;
#if defined(EXTERNAL)
uniform samplerExternalOES tex;
#else
uniform sampler2D tex;
#endif
uniform float alpha;
varying vec2 v_coords;
uniform float u_corner_x;
uniform float u_corner_y;
uniform float u_corner_w;
uniform float u_corner_h;
uniform float u_corner_r;
#if defined(DEBUG_FLAGS)
uniform float tint;
#endif
float roundedBoxSDF(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void main() {
    vec4 color = texture2D(tex, v_coords);
    float lx = gl_FragCoord.x - u_corner_x;
    float ly = gl_FragCoord.y - u_corner_y;
    vec2 half_size = vec2(u_corner_w, u_corner_h) * 0.5;
    float dist = roundedBoxSDF(vec2(lx, ly) - half_size, half_size, u_corner_r);
    float mask = 1.0 - smoothstep(-0.5, 0.5, dist);
#if defined(NO_ALPHA)
    color = vec4(color.rgb, mask) * alpha;
#else
    color *= mask * alpha;
#endif
#if defined(DEBUG_FLAGS)
    if (tint == 1.0) color = vec4(0.0, 0.2, 0.0, 0.2) + color * 0.8;
#endif
    gl_FragColor = color;
}
";

/// GLSL fragment shader that draws a solid-colour rounded rectangle ring —
/// the area between an outer rounded rect and an inner rounded rect.
const ROUNDED_BORDER_FRAG: &str = r"
//_DEFINES_
#if defined(EXTERNAL)
#extension GL_OES_EGL_image_external : require
#endif
precision highp float;
#if defined(EXTERNAL)
uniform samplerExternalOES tex;
#else
uniform sampler2D tex;
#endif
uniform float alpha;
varying vec2 v_coords;
uniform float u_outer_x;
uniform float u_outer_y;
uniform float u_outer_w;
uniform float u_outer_h;
uniform float u_bw;
uniform float u_radius_outer;
uniform float u_radius_inner;
uniform float u_color_r;
uniform float u_color_g;
uniform float u_color_b;
uniform float u_color_a;
#if defined(DEBUG_FLAGS)
uniform float tint;
#endif
float roundedBoxSDF(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void main() {
    float lx = gl_FragCoord.x - u_outer_x;
    float ly = gl_FragCoord.y - u_outer_y;
    vec2 outer_half = vec2(u_outer_w, u_outer_h) * 0.5;
    vec2 inner_half = outer_half - vec2(u_bw);
    float outer_dist = roundedBoxSDF(vec2(lx, ly) - outer_half, outer_half, u_radius_outer);
    float inner_dist = roundedBoxSDF(vec2(lx, ly) - outer_half, inner_half, u_radius_inner);
    float in_outer = 1.0 - smoothstep(-0.5, 0.5, outer_dist);
    float out_inner = smoothstep(-0.5, 0.5, inner_dist);
    float mask = in_outer * out_inner;
    // Premultiply alpha: GLES uses premultiplied blending (GL_ONE, GL_ONE_MINUS_SRC_ALPHA).
    vec4 premult = vec4(u_color_r * u_color_a, u_color_g * u_color_a, u_color_b * u_color_a, u_color_a);
    vec4 color = premult * mask;
    // Anchor tex so strict Mesa GLSL linkers keep the sampler uniform live.
    color += texture2D(tex, v_coords) * 0.0;
#if defined(DEBUG_FLAGS)
    if (tint == 1.0) color = vec4(0.0, 0.0, 0.2, 0.2) + color * 0.8;
#endif
    gl_FragColor = color * alpha;
}
";

// ─── Shader compilation ───────────────────────────────────────────────────────

fn compile_rounded_corner_shader(renderer: &mut GlesRenderer) -> Option<GlesTexProgram> {
    let uniforms = [
        UniformName::new("u_corner_x", UniformType::_1f),
        UniformName::new("u_corner_y", UniformType::_1f),
        UniformName::new("u_corner_w", UniformType::_1f),
        UniformName::new("u_corner_h", UniformType::_1f),
        UniformName::new("u_corner_r", UniformType::_1f),
    ];
    match renderer.compile_custom_texture_shader(ROUNDED_CORNER_FRAG, &uniforms) {
        Ok(p) => Some(p),
        Err(e) => {
            eprintln!("axrwl: rounded corner shader did not compile: {e}");
            None
        }
    }
}

fn compile_rounded_border_shader(renderer: &mut GlesRenderer) -> Option<GlesTexProgram> {
    let uniforms = [
        UniformName::new("u_outer_x",      UniformType::_1f),
        UniformName::new("u_outer_y",      UniformType::_1f),
        UniformName::new("u_outer_w",      UniformType::_1f),
        UniformName::new("u_outer_h",      UniformType::_1f),
        UniformName::new("u_bw",           UniformType::_1f),
        UniformName::new("u_radius_outer", UniformType::_1f),
        UniformName::new("u_radius_inner", UniformType::_1f),
        UniformName::new("u_color_r",      UniformType::_1f),
        UniformName::new("u_color_g",      UniformType::_1f),
        UniformName::new("u_color_b",      UniformType::_1f),
        UniformName::new("u_color_a",      UniformType::_1f),
    ];
    match renderer.compile_custom_texture_shader(ROUNDED_BORDER_FRAG, &uniforms) {
        Ok(p) => Some(p),
        Err(e) => {
            eprintln!("axrwl: rounded border shader did not compile: {e}");
            None
        }
    }
}

fn make_border_dummy_buffer() -> MemoryRenderBuffer {
    MemoryRenderBuffer::from_slice(
        &[255u8, 255, 255, 255],
        Fourcc::Argb8888,
        (1, 1),
        1,
        Transform::Normal,
        None,
    )
}

// ─── Grouped backend state ────────────────────────────────────────────────────

/// All GPU-side state for rounded-corner rendering, held per backend device.
///
/// Backends store a single `rounded: RoundedCornerState` field instead of
/// three separate shader/buffer fields.
pub(crate) struct RoundedCornerState {
    /// Pre-compiled window-corner clipping shader (`None` = compile failed).
    pub corner_shader:       Option<GlesTexProgram>,
    /// Pre-compiled border-ring shader (`None` = compile failed).
    pub border_shader:       Option<GlesTexProgram>,
    /// 1×1 white dummy buffer used as the texture carrier for border elements.
    pub dummy_border_buffer: MemoryRenderBuffer,
}

impl RoundedCornerState {
    /// Compile shaders and create the dummy buffer on `renderer`.
    /// Called once per GPU device at backend initialisation time.
    pub(crate) fn init(renderer: &mut GlesRenderer) -> Self {
        Self {
            corner_shader:       compile_rounded_corner_shader(renderer),
            border_shader:       compile_rounded_border_shader(renderer),
            dummy_border_buffer: make_border_dummy_buffer(),
        }
    }
}

impl std::fmt::Debug for RoundedCornerState {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("RoundedCornerState")
            .field("corner_shader", &self.corner_shader.is_some())
            .field("border_shader", &self.border_shader.is_some())
            .finish_non_exhaustive()
    }
}

// ─── RoundedWindowElem ────────────────────────────────────────────────────────

/// A texture render element decorated with per-frame corner-rounding uniforms.
/// During rendering it overrides the default texture program with the
/// pre-compiled rounded-corner shader. Generic over the wrapped element so it
/// can round both live window surfaces and scaled overview thumbnails.
pub(crate) struct RoundedElem<E> {
    pub(crate) inner:    E,
    /// Window bottom-left X in physical pixels (`gl_FragCoord` origin).
    pub(crate) corner_x: f32,
    /// Window bottom-left Y in physical pixels (`gl_FragCoord` origin).
    pub(crate) corner_y: f32,
    /// Window width in physical pixels.
    pub(crate) corner_w: f32,
    /// Window height in physical pixels.
    pub(crate) corner_h: f32,
    /// Corner radius in physical pixels.
    pub(crate) corner_r: f32,
    pub(crate) program:  GlesTexProgram,
}


impl<E> std::fmt::Debug for RoundedElem<E> {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("RoundedElem")
            .field("corner_x", &self.corner_x)
            .field("corner_y", &self.corner_y)
            .field("corner_w", &self.corner_w)
            .field("corner_h", &self.corner_h)
            .finish_non_exhaustive()
    }
}

impl<E: Element> Element for RoundedElem<E> {
    fn id(&self) -> &Id { self.inner.id() }
    fn current_commit(&self) -> CommitCounter { self.inner.current_commit() }
    fn geometry(&self, scale: Scale<f64>) -> Rectangle<i32, Physical> { self.inner.geometry(scale) }
    fn src(&self) -> Rectangle<f64, BufferCoords> { self.inner.src() }
    fn damage_since(
        &self,
        scale: Scale<f64>,
        commit: Option<CommitCounter>,
    ) -> DamageSet<i32, Physical> {
        self.inner.damage_since(scale, commit)
    }
    fn opaque_regions(&self, _scale: Scale<f64>) -> OpaqueRegions<i32, Physical> {
        // Rounded corners have transparent pixels — report no opaque region.
        OpaqueRegions::default()
    }
    fn alpha(&self) -> f32 { self.inner.alpha() }
    fn kind(&self) -> Kind { self.inner.kind() }
}

impl<E: RenderElement<GlesRenderer>> RenderElement<GlesRenderer> for RoundedElem<E> {
    fn draw(
        &self,
        frame: &mut GlesFrame<'_, '_>,
        src: Rectangle<f64, BufferCoords>,
        dst: Rectangle<i32, Physical>,
        damage: &[Rectangle<i32, Physical>],
        opaque_regions: &[Rectangle<i32, Physical>],
        cache: Option<&UserDataMap>,
    ) -> Result<(), GlesError> {
        let uniforms: Vec<Uniform<'static>> = vec![
            Uniform::new("u_corner_x", self.corner_x),
            Uniform::new("u_corner_y", self.corner_y),
            Uniform::new("u_corner_w", self.corner_w),
            Uniform::new("u_corner_h", self.corner_h),
            Uniform::new("u_corner_r", self.corner_r),
        ];
        frame.override_default_tex_program(self.program.clone(), uniforms);
        let result = RenderElement::<GlesRenderer>::draw(
            &self.inner, frame, src, dst, damage, opaque_regions, cache,
        );
        frame.clear_tex_program_override();
        result
    }

    fn underlying_storage(&self, _renderer: &mut GlesRenderer) -> Option<UnderlyingStorage<'_>> {
        // Prevent DRM hardware-plane direct scanout — corners must go through the shader.
        None
    }
}

// ─── RoundedBorderElem ────────────────────────────────────────────────────────

/// A render element that draws a solid-colour rounded rectangle ring around
/// one window, replacing the four flat `SolidColorRenderElement` strips.
pub(crate) struct RoundedBorderElem {
    pub(crate) id:           Id,
    pub(crate) commit:       CommitCounter,
    /// 1×1 dummy texture stretched to the outer border rect.
    pub(crate) inner:        MemoryRenderBufferRenderElement<GlesRenderer>,
    /// `gl_FragCoord` X of the outer rect's left edge.
    pub(crate) outer_x:      f32,
    /// `gl_FragCoord` Y of the outer rect's bottom edge (OpenGL Y-up).
    pub(crate) outer_y:      f32,
    pub(crate) outer_w:      f32,
    pub(crate) outer_h:      f32,
    /// Border width in physical pixels.
    pub(crate) bw:           f32,
    pub(crate) radius_outer: f32,
    pub(crate) radius_inner: f32,
    pub(crate) color:        [f32; 4],
    pub(crate) program:      GlesTexProgram,
}

impl std::fmt::Debug for RoundedBorderElem {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.debug_struct("RoundedBorderElem")
            .field("outer_x", &self.outer_x)
            .field("outer_y", &self.outer_y)
            .finish_non_exhaustive()
    }
}

impl Element for RoundedBorderElem {
    fn id(&self) -> &Id { &self.id }
    fn current_commit(&self) -> CommitCounter { self.commit }
    fn geometry(&self, scale: Scale<f64>) -> Rectangle<i32, Physical> { self.inner.geometry(scale) }
    fn src(&self) -> Rectangle<f64, BufferCoords> { self.inner.src() }
    fn damage_since(
        &self,
        scale: Scale<f64>,
        _commit: Option<CommitCounter>,
    ) -> DamageSet<i32, Physical> {
        // Always report the full ring as damaged in *element-local* coordinates
        // (origin = (0, 0), the top-left of the element's bounding rect).
        // The damage tracker adds the element's output-space location on top of
        // whatever we return here, so returning self.inner.geometry() — which
        // already contains the absolute position — would double-count it and
        // shift the damage rectangle off the actual ring, causing the top-left
        // borders to be skipped by the scissor test.  Border rings are thin;
        // repainting them unconditionally on every frame is negligible overhead.
        DamageSet::from_slice(&[Rectangle::from_size(self.inner.geometry(scale).size)])
    }
    fn opaque_regions(&self, _scale: Scale<f64>) -> OpaqueRegions<i32, Physical> {
        OpaqueRegions::default()
    }
    fn alpha(&self) -> f32 { 1.0 }
    fn kind(&self) -> Kind { Kind::Unspecified }
}

impl RenderElement<GlesRenderer> for RoundedBorderElem {
    fn draw(
        &self,
        frame: &mut GlesFrame<'_, '_>,
        src: Rectangle<f64, BufferCoords>,
        dst: Rectangle<i32, Physical>,
        _damage: &[Rectangle<i32, Physical>],
        opaque_regions: &[Rectangle<i32, Physical>],
        cache: Option<&UserDataMap>,
    ) -> Result<(), GlesError> {
        let uniforms: Vec<Uniform<'static>> = vec![
            Uniform::new("u_outer_x",      self.outer_x),
            Uniform::new("u_outer_y",      self.outer_y),
            Uniform::new("u_outer_w",      self.outer_w),
            Uniform::new("u_outer_h",      self.outer_h),
            Uniform::new("u_bw",           self.bw),
            Uniform::new("u_radius_outer", self.radius_outer),
            Uniform::new("u_radius_inner", self.radius_inner),
            Uniform::new("u_color_r",      self.color[0]),
            Uniform::new("u_color_g",      self.color[1]),
            Uniform::new("u_color_b",      self.color[2]),
            Uniform::new("u_color_a",      self.color[3]),
        ];
        frame.override_default_tex_program(self.program.clone(), uniforms);
        // Always repaint the full ring bounding rect rather than the clipped
        // damage rects from the tracker.  The tracker subtracts opaque regions
        // of elements in front (bar, cursor), which can incorrectly exclude
        // the ring's top/left borders when area_x/area_y > 0.  Rings are thin
        // strips with negligible GPU cost, so full repaints are fine.
        let full_rect = [Rectangle::from_size(dst.size)];
        let result = RenderElement::<GlesRenderer>::draw(
            &self.inner, frame, src, dst, &full_rect, opaque_regions, cache,
        );
        frame.clear_tex_program_override();
        result
    }

    fn underlying_storage(&self, _renderer: &mut GlesRenderer) -> Option<UnderlyingStorage<'_>> {
        None
    }
}

