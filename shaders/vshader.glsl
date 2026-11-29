#version 410

/* geometry inputs from the vertex buffer will 
   come in as vec2 objects */
in vec2 vPosition;

/* A simple vertex shader that passes through the vertex position. 
   gl_Position is a special glsl variable that expresses the 
   position of the vertex in clip coordinates. It is a vec4,
   so we set z to 0 and w to 1. */
void main(){
    gl_Position =  vec4(vPosition , 0., 1.);
}
