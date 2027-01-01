# P41 matched cloud diagnostic, not Android benchmark
CI run 53068576495, Godot 3.6.3, standard public Linux llvmpipe, 960×432, Ultra, Vale, Kairo, 5 AI, daylight clear, adaptive off, 10 s warm-up and 20 s sample.
P40 GLES2 492 frames, 24.60 FPS / P95 46.741 ms / P99 48.509 ms / 4 stalls >50 ms / median vertices 340341 / median draws 121.
P41 GLES2 487 frames, 24.32 FPS / P95 47.853 ms / P99 48.344 ms / 4 stalls / median vertices 357561 / median draws 120.
P40 GLES3 224 frames, 11.19 FPS / P95 119.522 ms / P99 121.263 ms / 224 stalls / median vertices 823389 / draw 180.
P41 GLES3 226 frames, 11.28 FPS / P95 116.183 ms / P99 121.220 ms / 226 stalls / median vertices 841911 / draw 180.
GLES2 relative mean fps -1.14%, P95 +2.38%; GLES3 relative mean fps +.78%, P95 -2.79%. No severe regression in this single matched software diagnostic; GLES3 software stalls expected and not Android evidence. Engine static memory 72.71→76.03 MB GLES2; 41.24→41.79 MB GLES3. Native headless and actual boot time recorded separately; no claim for HP. P40 and P41 matched source main scene startup times 1067.8→1032.5 ms (GLES2); 1038.3→1017.4 ms (GLES3); boot cold scene and full interactive time separate runtime capture. Raw artifacts preserved privately.
