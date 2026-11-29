#version 410

/* Sources:
Add additional sources below as needed

basic ray marching, Jamie Wong
  http://jamie-wong.com/2016/07/15/ray-marching-signed-distance-functions/
  https://www.shadertoy.com/user/jlfwong
  https://www.shadertoy.com/view/XtcGWn
*/

/*width and height of OpengGL viewport*/
uniform vec2 iResolution;
uniform float iTime; /* time in seconds since the program started */

/* xy current mouse drag location in pixels, 0,0 is lower left
   zw last click location
   zw are negative if mouse button is up
   See https://www.shadertoy.com/view/ldjSzd for full specs
*/
uniform vec4 iMouse;

/* may not need this for the midterm, but provided in 
   case you want to access a texture */
uniform sampler2D tex0; /* texture unit 0 */

/* Fragment shader output is a single vec4. 
   What color should we make this pixel? */
out vec4 fragColor;

/* A user defined Material type
   Example usage:

   Material mat;
   mat.ambient = vec3(1., 0., 0);
*/
struct Material {
  vec3 ambient;
  vec3 diffuse;
  vec3 specular;
  float shininess;
};



/*TODO: start writing your code below */

const int MAX_STEPS = 400;    /* max marching steps */
const float MIN_DIST = 0.0;   /* checking for self interesections */
const float MAX_DIST = 100.0; /* max marching distance */
const float EPS = 0.0001;     /* when are you close enough */

/* This is the main ShaderToy function, given an input fragment
   coordinate, compute and set the output fragment color */
void mainImage1(out vec4 fragColor, in vec2 fragCoord){
  /* TODO: feel free to keep or replace any of this,
     but your main ray marching functions should go
     in this function */

  /* uv is in the range 0..1, but is not corrected for aspect */
  vec2 uv = fragCoord/iResolution.xy;
  vec2 muv = iMouse.xy/iResolution.xy;
  vec2 p = fragCoord/iResolution.yy;  /* p is corrected for aspect */
  vec4 background = vec4(uv.x,uv.y,0,1.);

  /* this is just a demo, you will probably replace this */
  fragColor = background;
  float d = length(p-vec2(0.5,0.5));
  if (d < 0.2+0.03*sin(iTime)){
    fragColor = vec4(muv.x,muv.y,0,1);
    if(iMouse.z < 0.){
      fragColor = vec4(0,muv.x,muv.y,1);
    }
  }
}

void mainImage2(out vec4 fragColor, in vec2 fragCoord){
   fragColor = vec4(fragCoord.xy/iResolution.xy, 0.5 + 0.5*sin(iTime), 1.0);
}

/* You can have multiple mainImageN functions
   and pick the one you want here then reload shaders */
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  mainImage2(fragColor, fragCoord);
}

/* function prototypes, implementation can appear later */

/* Transformation matrices. These implementations will be provided
   to you. Each one returns a 4x4 matrix */
mat4 translate(vec3 amt);

/* angles are in radians, rotations are clockwise */
mat4 rotateX(float theta);
mat4 rotateY(float theta);
mat4 rotateZ(float theta);

/* scaling factors in x,y,z directions */
mat4 scale(vec3 amt);

/* Required ray marching function prototypes are below.
   You may not modify these prototypes (unless you
   are implementing an optional feature and ask first),
   but you can add more functions as needed */

/* Computes a normalized vector in _eye space_ along ray march direction
   for a given fragCoord.
    vec2 screenSize: Size of the screen in pixels
    vec2 fragCoord: Location of current fragment in pixel coordinates
    float fovyDeg: Total field of view in the y-direction in eye space (in degrees) between top and bottom of image.
   Assumes rays are radially symmetric about the n=[0,0,-1] vector
*/
vec3 rayDirection(vec2 screenSize, vec2 fragCoord, float fovyDeg);

/* SDF for entire scene. Composed of CSG operators, point transforms, and
   and basic SDF calls. Returns vec2 where s component is material ID, and t
   component is SDF value */
vec2 sceneSDF(vec3 p);

/* Return the ID of the surface and the shortest distance
   from the eye to the scene surface along
   the ray direction. If no object is seen, or the maximum number of steps
   is reached, return (-1., MAX_DIST).

   vec3 eye: origin of ray
   vec3 dir: normalized direction of ray
   float stop: max ray parameter for sampling scene.
     Do not march past eye+dir*stop
*/
vec2 rayMarch(vec3 eye, vec3 dir, float stop);

/* Lookup material properties given a float ID */
Material getMaterial(float id);

/* estimate gradient at surface point. Assumes p
   is on surface. Returns a normalized vector */
vec3 estimateNormal(vec3 p);

/* Illuminates the point p with surface material mat
   as seen from the given  eye location using the
   phong lighting model with shadows. */
vec3 phongLighting(vec3 eye, vec3 p, Material mat);

/* Compute the Phong contribution from a single
   light source at lightPos with a given lightIntensity
   in the r,g,b components */
vec3 phongContrib(vec3 eye, vec3 p, Material mat,
                          vec3 lightPos, vec3 lightIntensity);

/* Return true if the point p is in the shadow of the
    light at lightPos */
bool inShadow(vec3 p, vec3 lightPos);

/* convert from eye space to world space. Note this is
    inverse of your view matrix from lab 5 */
mat4 cameraMatrix(vec3 eye, vec3 at, vec3 up);

/* Tranform implementations. You do not need
   to modify or understand their implmentation */

mat4 translate(vec3 amt) {
  return mat4(
    vec4(1.,0.,0.,0.),
    vec4(0.,1.,0.,0.),
    vec4(0.,0.,1.,0.),
    vec4(amt,1.)
  );
}

mat4 rotateX(float theta) {
    float c = cos(theta);
    float s = sin(theta);
    return mat4(
        vec4(1., 0., 0., 0.),
        vec4(0., c, s, 0.),
        vec4(0., -s, c, 0.),
        vec4(0., 0., 0., 1.)
    );
}

mat4 rotateY(float theta) {
    float c = cos(theta);
    float s = sin(theta);
    return mat4(
        vec4(c, 0., -s, 0.),
        vec4(0., 1., 0., 0.),
        vec4(s, 0., c, 0.),
        vec4(0., 0., 0., 1.)
    );
}

mat4 rotateZ(float theta) {
    float c = cos(theta);
    float s = sin(theta);
    return mat4(
        vec4(c, s, 0., 0.),
        vec4(-s, c, 0., 0.),
        vec4(0., 0., 1., 0.),
        vec4(0., 0., 0., 1.)
    );
}

mat4 scale(vec3 amt) {
  return mat4(
    vec4(amt.x,0.,0.,0.),
    vec4(0.,amt.y,0.,0.),
    vec4(0.,0.,amt.z,0.),
    vec4(0.,0.,0.,1.)
  );
}



/* Signed distance functions for given sample point p,
   Feel free to add more SDFs  */

/* a sphere of radius r, centered at origin */
float sphereSDF(vec3 p, float r){
  return length(p) - r;
}

/* plane normal to unit vector n
    h: value of dot(p_0,-n), for some point in the plane */
float planeSDF(vec3 p, vec3 n, float h){
  return dot(p,n) + h;
}

/* Implementation of function prototypes can go below.
   Some have been started for you but are incomplete
*/

vec3 rayDirection(vec2 screenSize, vec2 fragCoord, float fovyDeg){
  /* TODO: implement this function stub */
  return vec3(0.);
}

Material getMaterial(float id){
  /* Set a default material */
  Material mat;
  mat.ambient = vec3(0.3);
  mat.shininess = 0.;
  mat.specular = vec3(1.);
  mat.diffuse = vec3(0.8);

  /* check if id is close to given value */
  if(abs(id-1.)<EPS){
    mat.diffuse = vec3(0.7, 0.2, 0.2);
    mat.shininess = 50.0;
  }

  /* TODO: add additional materials as needed */

  return mat;
}

/* GLSL expects this function for all fragment shaders */
void main() {
  /* This is just a thin wrapper to mesh onto
     shaderToy syntax */
  mainImage(fragColor, gl_FragCoord.xy);
}