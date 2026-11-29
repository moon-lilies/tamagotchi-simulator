/* Tamagotchi Simulator - raymarched pet (Shadertoy version)
   CS 40 final project by Jules Cruz, Persephone Moon, and Paris Kampel.

   The original runs in a Qt/C++ app that sends the pet's current events to
   this shader as uniforms. This version cycles through every animation on
   its own so it can run on Shadertoy: idle, feed, pet, play, clean, sleep,
   discipline, and death. See the DEMO CONTROLS at the bottom to hold one.

   Bounce animation and smooth-minimum blending adapted from Inigo Quilez's
   "Happy Jumping" tutorial. smoothstep/mix usage follows The Book of Shaders. */

/* EVENT FLAGS: in the Qt app these are uniforms set by the C++ widget;
   here they are plain globals set by the demo wrapper at the bottom. */
int being_fed = 0;
int sleeping = 0;
int being_pet = 0;
int playing = 0;
int being_cleaned = 0;
int being_disciplined = 0;

/* death */
int dead = 0;
float death_start_time = 0.0;

float discipline_start_time = 0.0;

const int MAX_STEPS = 400;     /* max marching steps */
const float MIN_DIST = 0.0;    /* checking for self interesections */
const float MAX_DIST = 100.0;  /* max marching distance */
const float EPS = 0.00001;     /* when are you close enough */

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

/* Computes a normalized vector in _eye space_ along ray march direction
   for a given fragCoord.
      vec2 screenSize: Size of the screen in pixels
      vec2 fragCoord: Location of current fragment in pixel coordinates
      float fovyDeg: Total field of view in the y-direction in eye space
                     (in degrees) between top and bottom of image.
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

float cubeSDF(vec3 p) {
   vec3 d = abs(p) - vec3(1.0, 1.0, 1.0);
   float insideDist = min(max(d.x, max(d.y, d.z)), 0.0);
   float outsideDist = length(max(d, 0.0));
   return insideDist + outsideDist;
}

float sphubeSDF(float distA, float distB) {
   return max(distA, distB);
}

float cheeseSDF(float distA, float distB) {
   return max(distA, -distB);
}

/* plane normal to unit vector n
    h: value of dot(p_0,-n), for some point in the plane */
float planeSDF(vec3 p, vec3 n, float h){
  return dot(p,n) + h;
}

// referenced from Inigo Quilez "Happy Jumping" on Youtube
// creates an elipsoid
float elipsoidSDF(vec3 p, vec3 rad) {
   float k0 = length(p/rad);
   float k1 = length(p/rad/rad);
   return k0*(k0-1.0)/k1;
}

/* smooth two shapes together */
float smin(float a, float b, float k) {
   float h = max(k - abs(a-b), 0.0);
   return min(a,b) - h*h/(k*4.0);
}

float rand1(float n) {
   return fract(sin(n) * 43758.55);
}

vec3 rand3(float n) {
   return vec3(
      rand1(n),
      rand1(n + 17.0),
      rand1(n + 31.0)
   );
}

float main_bodySDF(vec3 p) {
   float y = 0.0;
   if (sleeping == 0) { //animate only when awake
      float t = fract(iTime);
      y = 0.5*t*(1.0-t);
   }
   vec3 cen = vec3(0.0, y, 0.0);
   float sy = 0.5 + 0.5*y;
   float sz = 1.0/sy;
   vec3 rad = vec3(0.18, 0.18*sy, 0.18*sz);

   /* use q instead of p to make all shapes follow bouncing animation */
   vec3 q = p - cen; // idle character animation

   /* death animation */
   float deathT = iTime - death_start_time;
   if (dead == 1) {
      float shake = 0.012 * (1.0 - smoothstep(0.0, 1.0, deathT));
      q.x += shake * sin(80.0 * deathT + p.y * 25.0);
      q.y += shake * cos(95.0 * deathT + p.x * 20.0);
   }

   // GENERAL BODY SHAPE
   float d = elipsoidSDF(p-cen, rad);
   vec3 head = q - vec3(0, 0.28, 0);
   float d2 = elipsoidSDF(head, vec3(0.2));
   float body = smin(d, d2, 0.3);

   // LEFT EAR
   mat4 mat = rotateX(80.2);
   vec3 p_transform = (inverse(mat)*vec4(q, 1.0)).xyz;
   mat = translate(vec3(0, -0.1, 0.5));
   p_transform = (inverse(mat)*vec4(p_transform, 1.0)).xyz;
   float left_ear = elipsoidSDF(p_transform, rad/2.0);

   // RIGHT EAR
   mat = rotateX(79.95);
   p_transform = (inverse(mat)*vec4(q, 1.0)).xyz;
   mat = translate(vec3(0.05, 0.03, 0.5));
   p_transform = (inverse(mat)*vec4(p_transform, 1.0)).xyz;
   float right_ear = elipsoidSDF(p_transform, rad/2.0);

   body = smin(left_ear, body, 0.04);
   body = smin(right_ear, body, 0.04);

   if (being_fed == 1 || being_disciplined == 1) {
      //MOUTH WITH CHEWING ANIMATION
      float chew = 0.5 + 0.5 * sin(iTime * 12.0);
      float mouthRadius = mix(0.03, 0.05, chew);
      float squash = mix(0.5, 1.0, chew);

      mat = translate(vec3(0.18, 0.2, .075));
      p_transform = (inverse(mat) * vec4(q, 1.0)).xyz;

      mat = scale(vec3(1.0, squash, 1.0));
      p_transform = (inverse(mat) * vec4(p_transform, 1.0)).xyz;

      float mouth = sphereSDF(p_transform, mouthRadius);
      body = max(-mouth, body);
   }

   return body;
}

vec3 rayDirection(vec2 screenSize, vec2 fragCoord, float fovyDeg){
  vec2 xy = fragCoord - screenSize / 2.0;
  float z = screenSize.y / tan(radians(fovyDeg) / 2.0);
  return normalize(vec3(xy, -z));
}

float heartSDF(vec3 q) {
   float sy = 0.5 + 0.5*0.5;
   float sz = 1.0/sy;
   vec3 rad = vec3(0.10, 0.14*sy, 0.18*sz);

   mat4 mat = rotateX(80.7);
   vec3 p_transform = (inverse(mat)*vec4(q, 1.0)).xyz;
   mat = translate(vec3(0.7, 0.23, 0.25));
   p_transform = (inverse(mat)*vec4(p_transform, 1.0)).xyz;
   float left_half = elipsoidSDF(p_transform, rad*0.65);

   mat = rotateX(60.95);
   p_transform = (inverse(mat)*vec4(q, 1.0)).xyz;
   mat = translate(vec3(0.7, 0.1, 0.4));
   p_transform = (inverse(mat)*vec4(p_transform, 1.0)).xyz;
   float right_half = elipsoidSDF(p_transform, rad*0.65);

   float heart = smin(left_half, right_half, 0.1);
   return heart;
}

vec2 sceneSDF(vec3 p) {
   p.y += 0.25; //shift character downwards a little bit
   float body;
   float colorID = 0.0; //set up colors
   float ground = p.y - (-0.18);
   body = ground;
   colorID = 5.0; //set ground to green

   /* MAIN BODY (referenced from "Happy Jumping" - Inigo Quilez on Youtube)*/
   float deathT = iTime - death_start_time;
   if (dead == 0 || (dead == 1 && deathT < 2.2)) {
      float mainBody = main_bodySDF(p);
      if (mainBody < ground) {
         body = mainBody;
         colorID = 1.0; // white body
      }

      float y = 0.0;
      if (sleeping == 0) { // animate only when awake
         float t = fract(iTime);
         y = 0.5*t*(1.0-t);
      }
      vec3 cen = vec3(0.0, y, 0.0);
      vec3 q = p - cen; // character idle animation
      
      //////////
      /* EYES */
      //////////
      float eyeRad = 0.03;
      if (dead == 1) {
         eyeRad = mix(0.03, 0.065, smoothstep(0.0, 0.8, deathT));
      }

      /* Left */
      mat4 mat_eyeL = translate(vec3(.14, 0.25, 0.14));
      vec3 p_eyeL = (inverse(mat_eyeL)*vec4(q, 1.0)).xyz;
      float left_eye = sphereSDF(p_eyeL, eyeRad);

      /* Right */
      mat4 mat_eyeR = translate(vec3(0.196, 0.25, .01));
      vec3 p_eyeR = (inverse(mat_eyeR)*vec4(q, 1.0)).xyz;
      float right_eye = sphereSDF(p_eyeR, eyeRad);

      /* Set eyes to black */
      if (left_eye < body) {
         body = left_eye;
         colorID = 3.0;
      }
      if (right_eye < body) {
         body = right_eye;
         colorID = 3.0;
      }

      if (sleeping == 1 || being_disciplined == 1) {
         //LEFT EYELID
         vec3 p_lidL = (inverse(mat_eyeL)*vec4(q, 1.0)).xyz;
         float left_lid = sphereSDF(p_lidL + vec3(0.0, -0.01, 0.0), 0.032);

         //RIGHT EYELID
         vec3 p_lidR = (inverse(mat_eyeR)*vec4(q, 1.0)).xyz;
         float right_lid = sphereSDF(p_lidR + vec3(0.0, -0.01, 0.0), 0.032);

         /* Set eyelids to white */
         if (left_lid < body) {
            body = left_lid;
            colorID = 1.0;
         }
         if (right_lid < body) {
            body = right_lid;
            colorID = 1.0;
         }
      }

      if (being_fed == 1) {
         /* FOOD */
         mat4 mat_food = translate(vec3(0.4, 0.1, .14));
         mat_food = mat_food * scale(vec3(0.07));
         vec3 p_food = (inverse(mat_food)*vec4(q, 1.0)).xyz;

         float sphereDist = sphereSDF(p_food / 1.15, 1.0) * 1.15;
         float cubeDist = cubeSDF(p_food) * 0.07;
         float cheese = cheeseSDF(cubeDist, sphereDist);
         
         /* Set food to yellow */
         if (cheese < body) {
            body = cheese;
            colorID = 2.0;
         }
      }

      if (playing == 1) {
         /* BALL */
         float bounce_t = fract(iTime * 1.5);
         float bounce_y = bounce_t*(1.0-bounce_t); 

         mat4 mat_ball = translate(vec3(0.35, 0.5 + bounce_y, 0.14));
         vec3 p_ball = (inverse(mat_ball)*vec4(q, 1.0)).xyz;
         float ball = sphereSDF(p_ball, 0.07);

         //set ball to purple
         if (ball < body) {
            body = ball;
            colorID = 4.0;
         }
      }

      if (being_cleaned == 1) {
         //BUBBLE BATH
         for (int i = 0; i < 40; i++) {
            float angle = (float(i) * 6.0) / 5.0;
            float x = 0.3 + 0.2 * sin((iTime*0.8) + float(i) * 0.7); 
            float y = 0.15 + 0.3 * sin((iTime*0.8) + float(i) * 0.5);
            float z = 0.14 + 0.2 * cos((iTime*0.8)  + float(i) * 0.9);
            float bubbleSize = 0.03 + 0.05*sin((iTime*0.8) + float(i) * 0.5);

            mat4 mat_bubble = translate(vec3(x, y, z));
            vec3 p_bubble = (inverse(mat_bubble)*vec4(q, 1.0)).xyz;
            float bubble = sphereSDF(p_bubble, bubbleSize);

            //set bubbles to bubble color
            if (bubble < body) {
               body = bubble;
               if (i % 2 == 0) {
                  colorID = 6.0; //bubble color 1
               } else {
                  colorID = 7.0; // bubble color 2
               }
            }
         }
      }

      if (being_pet == 1) {
         /* HEART */
         float heart = heartSDF(q);
         if (heart < body) {
            body = heart;
            colorID = 8.0;
         }
      }
   }

   /* EXPLOSION after pet disappears */
   if (dead == 1 && deathT >= 2.2) {
      // local time since explosion starts
      float t = deathT - 2.2;

      // center of explosion
      vec3 cen = vec3(0.0, 0.0, 0.0);

      // spheres flying outward
      for (int i=0; i<70; i++) {
         float fi = float(i);

         // random direction
         vec3 r = rand3(fi * 12.3);
         vec3 dir = normalize(r * 2.0 - 1.0);

         // speed + variance per particle
         float spd = mix(0.6, 1.6, rand1(fi * 9.7));

         // pos over time
         vec3 pos = cen + dir * spd * t;

         // particle radius shrinks over time
         float rad = mix(0.06, 0.0, smoothstep(0.0, 1.2, t));
         rad *= mix(0.6, 1.2, rand1(fi * 4.1));

         float boom = sphereSDF(p - pos, rad);

         if (boom < body) {
            body = boom;

            // alternate yellow and orange
            if (i % 2 == 0) {
               colorID = 9.0; // yellow
            } else {
               colorID = 10.0; // orange
            }
         }
      }
   }

   return vec2(colorID, body);
}

vec2 rayMarch(vec3 eye, vec3 dir, float stop) {
   vec2 depth = vec2(1, MIN_DIST);
   for (int i = 0; i < MAX_STEPS; i++) {
      vec2 dist = sceneSDF(eye + depth.y * dir);
      if (dist.y < EPS) {
         depth.x = dist.x;
         return depth;
      } 
      depth.y += clamp(dist.y, EPS, 1.0);
      if (depth.y >= stop) {
         return vec2(1, stop);
      }
   }
   return vec2(1, stop);
}

vec3 estimateNormal(vec3 p) {
   float e = 0.0001;
   vec2 dx = sceneSDF(p + vec3(e, 0, 0)) - sceneSDF(p - vec3(e, 0, 0));
   vec2 dy = sceneSDF(p + vec3(0, e, 0)) - sceneSDF(p - vec3(0, e, 0));
   vec2 dz = sceneSDF(p + vec3(0, 0, e)) - sceneSDF(p - vec3(0, 0, e));
   return normalize(vec3(dx.y, dy.y, dz.y));
}

vec3 phongLighting(vec3 eye, vec3 p, Material mat) {
   vec3 ambientlight = 0.5 * vec3(1.0, 1.0, 1.0);
   vec3 color = ambientlight  * mat.ambient;
   vec3 lightPos = vec3(4.0, 2.0, 4.0);
   vec3 lightIntensity = vec3(0.4, 0.4, 0.4);
   color += phongContrib(eye, p, mat, lightPos, lightIntensity);

   /* Turn off lights for sleep */
   if (sleeping == 1) {
      ambientlight = 0.1 * vec3(1.0, 1.0, 1.0);
      color = ambientlight  * mat.ambient;
      lightPos = vec3(4.0, 2.0, 4.0);
      lightIntensity = vec3(0.2, 0.2, 0.2);
      color += phongContrib(eye, p, mat, lightPos, lightIntensity);
   }

   /* Set screen to black when dead */
   if (dead == 1) {
      // return vec3(0.0, 0.0, 0.0);
   }

   return color;
}

vec3 phongContrib(vec3 eye, vec3 p, Material mat, vec3 lightPos, 
         vec3 lightIntensity) {
   vec3 N = estimateNormal(p);
   vec3 L = normalize(lightPos - p);
   vec3 V = normalize(eye - p);
   vec3 R = normalize(reflect(-L, N));

   float dotLN = dot(L, N);
   float dotRV = dot(R, V);

   // light not visible at this point
   if (dotLN < 0.0 || inShadow(p, lightPos)) {   
      return vec3(0.0, 0.0, 0.0);
   }

   // light reflection in opposite ditection as viewer
   if (dotRV < 0.0) {   
      return lightIntensity * (mat.diffuse * dotLN);
   }
   return lightIntensity * (mat.diffuse * dotLN + mat.specular * pow(dotRV, 
            mat.shininess));
}

bool inShadow(vec3 p, vec3 lightPos) {
   vec2 shadowBool = rayMarch(p + 20.0 * EPS * normalize((lightPos - p)), 
   normalize((lightPos - p)), MAX_DIST);
   if (shadowBool.y >= MAX_DIST - EPS) {
      return false;
   } else {
      return true;
   }
}

mat4 cameraMatrix(vec3 eye, vec3 at, vec3 up) {
   vec3 direction = normalize(at - eye);
   vec3 right = normalize(cross(direction, up));
   vec3 new_up = cross(right, direction);
   mat4 R = mat4(
      vec4(right, 0.0),
      vec4(new_up, 0.0),
      vec4(-direction, 0.0),
      vec4(0.0, 0.0, 0.0, 1)
   );
   mat4 T = mat4(
      1, 0, 0, eye.x,
      0, 1, 0, eye.y,
      0, 0, 1, eye.z,
      0, 0, 0, 1
   );
   mat4 view = T * R;
   return view;
}

Material getMaterial(float id){
  /* set default material */
  Material mat;
  mat.ambient = vec3(0.3);
  mat.shininess = 0.;
  mat.specular = vec3(1.);
  mat.diffuse = vec3(0.8);

  /* check if id is close to given value */
  /* MATERIAL 1 */
  if (abs(id - 1.0) < EPS) { 
      mat.ambient = vec3(1.0, 1.0, 1.0);
      mat.diffuse = vec3(0.0, 0.9, 0.9); // white for main body

      /* death tint + fade */
      if (dead == 1) {
         float deathT = iTime - death_start_time;
         vec3 deathBlue = vec3(0.20, 0.35, 0.75);

         float t = smoothstep(0.0, 1.5, deathT);
         mat.diffuse = mix(mat.diffuse, deathBlue, t);

         float dim = mix(1.0, 0.65, smoothstep(0.8,2.2, deathT));
         mat.diffuse *= dim;
         mat.ambient *= dim;
      }

      vec3 amb_red = vec3(0.4, 0.0, 0.0);
      vec3 diff_red = vec3(2.0, 0.1, 0.1);

      /* fade to red when disciplined */
      float fade;
      if (being_disciplined == 1) {
         fade = smoothstep(0.0, 4.0, iTime - discipline_start_time);
         mat.ambient = mix(mat.ambient, amb_red, fade);
         mat.diffuse = mix(mat.diffuse, diff_red, fade);
      }

      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 20.0;
  }

   /* MATERIAL 2 */
   else if (abs(id - 2.0) < EPS) {
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(2.5, 1.7, 0.0); // yellow
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 10.0;
   }

   /* MATERIAL 3 */
   else if (abs(id - 3.0) < EPS) {
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(0.1, 0.1, 0.1); // black for eyes
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 10.0;
   }
   else if (abs(id - 4.0) < EPS) {
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(0.5, 0.2, 1.0); // purple
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 10.0;
   }
   else if (abs(id - 5.0) < EPS) {
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(0.0, 1.0, 0.0); // green
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 10.0;
   }
   else if (abs(id - 6.0) < EPS) { // bubble material 1
      mat.ambient = vec3(0.8, 0.9, 1.0);
      mat.diffuse = vec3(0.7, 0.8, 1.0); 
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 100.0;
   }
   else if (abs(id - 7.0) < EPS) { // bubble material 2
      mat.ambient = vec3(0.8, 0.9, 1.0);
      mat.diffuse = vec3(0.8, 0.6, 1.0); 
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 100.0;
   }
   else if (abs(id - 8.0) < EPS) {
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(2.0, 0.1, 0.1); // red
      mat.specular = vec3(1.0, 1.0, 1.0);
      mat.shininess = 100.0;
   }

   /* EXPLOSION MATERIAL */
   else if (abs(id - 9.0) < EPS) { // yellow
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(2.8, 2.0, 0.2);
      mat.specular = vec3(1.0);
      mat.shininess = 60.0;
   }
   else if (abs(id - 10.0) < EPS) { // orange
      mat.ambient = vec3(0.2, 0.2, 0.2);
      mat.diffuse = vec3(2.6, 1.0, 0.1);
      mat.specular = vec3(1.0);
      mat.shininess = 40.0;
   }

   return mat;
}

/* This is the main ShaderToy function, given an input fragment
   coordinate, compute and set the output fragment color */
void mainImage1(out vec4 fragColor, in vec2 fragCoord) {
   vec3 dir = rayDirection(iResolution.xy, fragCoord, 45.0);
   vec3 eye = vec3(4.0, -0.17, 1.5);

   mat4 viewToWorld = cameraMatrix(eye, vec3(0.0), vec3(0.0, 1.0, 0.0));
   vec3 worldDir = (viewToWorld * vec4(dir, 0.0)).xyz;

   vec2 dist = rayMarch(eye + EPS * worldDir, worldDir, MAX_DIST);
   if (dist.y > MAX_DIST - EPS) {
      if (sleeping == 0) {
         fragColor = vec4(0.4, 0.6, 1.0, 1.0); // sky color for background
      }
      else {
         fragColor = vec4(0.0);
      }
      return;
   }

   vec3 p = eye + worldDir * dist.y;
   Material mat = getMaterial(dist.x);
   vec3 color = phongLighting(eye, p, mat);

   if (dead == 1) {
      float deathT = iTime - death_start_time;
      float fadeStart = 2.6;
      float fadeEnd = 4.0;
      float fade = smoothstep(fadeStart, fadeEnd, deathT);
      color *= (1.0 - fade);
   }

   fragColor = vec4(color, 1.0);
}

void mainImage2(out vec4 fragColor, in vec2 fragCoord){
   fragColor = vec4(fragCoord.xy/iResolution.xy, 0.5 + 0.5*sin(iTime), 1.0);
}


/* ===================== DEMO CONTROLS (Shadertoy) =====================
   In the real game, the Qt widget sends these flags to the shader as
   uniforms. Shadertoy has no custom uniforms, so this wrapper sets the
   flags itself to show each animation.

   FORCE_STATE = -1 cycles through every state automatically.
   Set it to one of the numbers below to hold a single state:
     0 idle   1 feed   2 pet   3 play   4 clean   5 sleep
     6 discipline   7 death                                          */
#define FORCE_STATE -1
#define PHASE_LEN 6.0   /* seconds each state lasts when cycling */

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
   float phase = floor(iTime / PHASE_LEN);
   float start = phase * PHASE_LEN;
   int state = int(mod(phase, 8.0));
   if (FORCE_STATE >= 0) {
      state = FORCE_STATE;
      start = 0.0;
   }

   being_fed         = (state == 1) ? 1 : 0;
   being_pet         = (state == 2) ? 1 : 0;
   playing           = (state == 3) ? 1 : 0;
   being_cleaned     = (state == 4) ? 1 : 0;
   sleeping          = (state == 5) ? 1 : 0;
   being_disciplined = (state == 6) ? 1 : 0;
   dead              = (state == 7) ? 1 : 0;
   discipline_start_time = start;
   death_start_time      = start;

   mainImage1(fragColor, fragCoord);
}
