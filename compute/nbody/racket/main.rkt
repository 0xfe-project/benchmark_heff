#lang racket/base
;; nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
;; 0.01, each body an flvector (x y z vx vy vz mass) mutated in place, pairs
;; i < j.  Prints the energy before and after, each as round(e * 1e9)
;; (floor(e * 1e9 + 0.5)).
(require racket/fixnum racket/flonum)

(define STEPS 10000000)
(define PI 3.141592653589793)
(define SOLAR-MASS (fl* (fl* 4.0 PI) PI))
(define DPY 365.24)

;; the fields' indices in a body's flvector
(define X 0) (define Y 1) (define Z 2) (define VX 3) (define VY 4) (define VZ 5) (define MASS 6)
(define-syntax-rule (ref b f) (flvector-ref b f))
(define-syntax-rule (set b f v) (flvector-set! b f v))

(define (planet x y z vx vy vz m)
  (flvector x y z (fl* vx DPY) (fl* vy DPY) (fl* vz DPY) (fl* m SOLAR-MASS)))

(define planets
  (list
   (planet 4.84143144246472090 -1.16032004402742839 -0.103622044471123109 0.00166007664274403694 0.00769901118419740425 -0.0000690460016972063023 0.000954791938424326609)
   (planet 8.34336671824457987 4.12479856412430479 -0.403523417114321381 -0.00276742510726862411 0.00499852801234917238 0.0000230417297573763929 0.000285885980666130812)
   (planet 12.8943695621391310 -15.1111514016986312 -0.223307578892655734 0.00296460137564761618 0.00237847173959480950 -0.0000296589568540237556 0.0000436624404335156298)
   (planet 15.3796971148509165 -25.9193146099879641 0.179258772950371181 0.00268067772490389322 0.00162824170038242295 -0.0000951592254519715870 0.0000515138902046611451)))

;; the Sun moving so that the momentum is 0 (the planets' momentum only)
(define sun
  (let loop ([ps planets] [px 0.0] [py 0.0] [pz 0.0])
    (if (null? ps)
        (flvector 0.0 0.0 0.0 (fl- 0.0 (fl/ px SOLAR-MASS)) (fl- 0.0 (fl/ py SOLAR-MASS))
                  (fl- 0.0 (fl/ pz SOLAR-MASS)) SOLAR-MASS)
        (let ([b (car ps)])
          (loop (cdr ps) (fl+ px (fl* (ref b VX) (ref b MASS))) (fl+ py (fl* (ref b VY) (ref b MASS)))
                (fl+ pz (fl* (ref b VZ) (ref b MASS))))))))

(define bodies (list->vector (cons sun planets)))
(define NB (vector-length bodies))

(define (advance dt)
  (for ([i (in-range NB)])
    (define b (vector-ref bodies i))
    (for ([j (in-range (fx+ i 1) NB)])
      (define o (vector-ref bodies j))
      (define dx (fl- (ref b X) (ref o X)))
      (define dy (fl- (ref b Y) (ref o Y)))
      (define dz (fl- (ref b Z) (ref o Z)))
      (define d2 (fl+ (fl+ (fl* dx dx) (fl* dy dy)) (fl* dz dz)))
      (define mag (fl/ dt (fl* d2 (flsqrt d2))))
      (define om (ref o MASS))
      (define bm (ref b MASS))
      (set b VX (fl- (ref b VX) (fl* (fl* dx om) mag)))
      (set b VY (fl- (ref b VY) (fl* (fl* dy om) mag)))
      (set b VZ (fl- (ref b VZ) (fl* (fl* dz om) mag)))
      (set o VX (fl+ (ref o VX) (fl* (fl* dx bm) mag)))
      (set o VY (fl+ (ref o VY) (fl* (fl* dy bm) mag)))
      (set o VZ (fl+ (ref o VZ) (fl* (fl* dz bm) mag)))))
  (for ([b (in-vector bodies)])
    (set b X (fl+ (ref b X) (fl* dt (ref b VX))))
    (set b Y (fl+ (ref b Y) (fl* dt (ref b VY))))
    (set b Z (fl+ (ref b Z) (fl* dt (ref b VZ))))))

(define (energy)
  (for/fold ([e 0.0]) ([i (in-range NB)])
    (define b (vector-ref bodies i))
    (define e1 (fl+ e (fl* (fl* 0.5 (ref b MASS))
                           (fl+ (fl+ (fl* (ref b VX) (ref b VX)) (fl* (ref b VY) (ref b VY)))
                                (fl* (ref b VZ) (ref b VZ))))))
    (for/fold ([e e1]) ([j (in-range (fx+ i 1) NB)])
      (define o (vector-ref bodies j))
      (define dx (fl- (ref b X) (ref o X)))
      (define dy (fl- (ref b Y) (ref o Y)))
      (define dz (fl- (ref b Z) (ref o Z)))
      (fl- e (fl/ (fl* (ref b MASS) (ref o MASS))
                  (flsqrt (fl+ (fl+ (fl* dx dx) (fl* dy dy)) (fl* dz dz))))))))

(define (nano e) (fl->exact-integer (flfloor (fl+ (fl* e 1000000000.0) 0.5))))

(define e0 (nano (energy)))
(for ([k (in-range STEPS)]) (advance 0.01))
(printf "~a ~a\n" e0 (nano (energy)))
