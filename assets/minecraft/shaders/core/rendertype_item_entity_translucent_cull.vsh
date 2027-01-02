#version 330
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:light.glsl>

in vec3 Position, Normal;
in vec4 Color;
in vec2 UV0, UV1;
in ivec2 UV2;
uniform sampler2D Sampler2;
out float cylindricalVertexDistance, sphericalVertexDistance;
out vec2 texCoord0, texCoord1, texCoord2;
out vec4 vertexColor;

void main() {
    // Only the GUI and first-person End Crystal models request tint #FAFEFB.
    // A tiny clip-space bias separates their base layer from the equal-depth
    // glint pass, leaving enchanted gear and the placed entity alone.
    bool crystal = all(equal(ivec4(Color * 255.0 + 0.5), ivec4(250,254,251,255)));
    vec4 clip = ProjMat * ModelViewMat * vec4(Position, 1.0);
    if (crystal) clip.z -= 0.000002 * clip.w;
    gl_Position = clip;
    vec4 tint = crystal ? vec4(1.0) : Color;
    vec4 lighting = texelFetch(Sampler2, UV2 / 16, 0);
    vertexColor = minecraft_mix_light(Light0_Direction, Light1_Direction, Normal, tint) * lighting;
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    sphericalVertexDistance = fog_spherical_distance(Position);
    texCoord0 = UV0;
    texCoord1 = UV1;
    texCoord2 = vec2(UV2);
}
