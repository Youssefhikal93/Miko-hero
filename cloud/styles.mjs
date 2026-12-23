// The picture styles, as prompt descriptions. On Cloudflare a style is words, not
// a separate model, so adding one is adding a line here. worker.mjs only looks a
// style up by name; this file owns what each look says.
//
// Every description names the medium, the way edges and shading are made and the
// palette, so two styles cannot read as the same look. Faces are always kept
// natural: a style changes how the child is drawn, never who the child is.

/** The style used for a name this build does not know, or for none at all. */
export const defaultStyle = "pictureBook";

// The three looks the app offers today, then the six under evaluation (ticket 86).
export const styleDirections = {
  pictureBook: "gouache picture book, expressive ink outlines and rich colors",
  watercolor: "delicate watercolor on cold press paper, soft luminous colors",
  colorful3d: "playful three-dimensional clay miniatures, soft cinematic lighting",
  classicWatercolor: "classic vintage storybook watercolor: fine pencil underdrawing showing through transparent wet-on-wet washes, pigment blooms and soft granulation, bare white paper kept as highlights, muted earthy palette of ochre, sage and dusty rose with a few clear accents, the child's face painted with gentle natural features",
  paperCutout: "layered paper cut-out collage: flat shapes cut from colored construction paper with crisp scissor edges, thin soft shadows between the layers, visible paper grain, a bold limited palette, no ink outlines, the child's face assembled from simple cut shapes that keep the real eyes, hair and skin tone",
  coloredPencil: "hand-drawn colored pencil on warm cream paper: visible diagonal hatching and cross-hatching strokes, waxy layered shading, soft pencil contours, paper tooth showing through the color, the child's face drawn with careful fine pencil detail",
  cozy3d: "cozy needle-felted wool and plush toy world photographed with a macro lens: fuzzy fibers, stitched seams, rounded soft shapes, warm lamplight glow with shallow depth of field, the child's face softly sculpted with clear eyes, nose and mouth",
  scandinavian: "Scandinavian mid-century children's book illustration: flat geometric shapes, a calm muted palette of dusty blue, mustard, sage and coral, simple stylised trees and houses, slightly misregistered risograph print grain, minimal detail, the child's face kept simple but with true hair color and skin tone",
  arabicStorybook: "Arabic storybook illustration inspired by Middle Eastern manuscript and children's book traditions: flat jewel tones of teal, ruby, indigo and gold leaf, fine-line detail, patterned textiles, arched windows and geometric arabesque borders, no calligraphy or lettering, the child's face drawn naturally and never replaced by ornament"
};

/** Looks added for evaluation, in the order the comparison page shows them. */
export const evaluatedStyles = ["classicWatercolor", "paperCutout", "coloredPencil", "cozy3d", "scandinavian", "arabicStorybook"];

/** The style name to draw with: [name] when known, else the default. */
export function styleName(name) {
  return typeof name === "string" && Object.hasOwn(styleDirections, name) ? name : defaultStyle;
}

/** The prompt description of [name], falling back to the default style's. */
export function styleDirection(name) {
  return styleDirections[styleName(name)];
}
