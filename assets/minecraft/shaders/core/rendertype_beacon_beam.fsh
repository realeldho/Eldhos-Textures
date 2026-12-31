#version 330
uniform sampler2D Sampler0;
in vec2 texCoord0;
out vec4 fragColor;
// Keep the beam hidden with a valid sampler and no depth writes.
void main() {
    vec4 beam = texture(Sampler0, texCoord0);
    if (beam.a >= 0.0) discard;
    fragColor = beam;
}
