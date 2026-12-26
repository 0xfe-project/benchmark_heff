// shapes: an array of Shape objects (a sealed abstract class, a final
// subclass per kind with area, perimeter and scale), measured and rescaled
// in place.  Java never fuses a*b+c on its own.
public class Main {
    static final int COUNT = 1000;
    static final int PASSES = 100_000;
    static final double PI = 3.141592653589793;

    static sealed abstract class Shape permits Circle, Rect, Tri {
        abstract double area();
        abstract double perimeter();
        abstract void scale(double f);
    }

    static final class Circle extends Shape {
        double a;
        Circle(double a) { this.a = a; }
        double area() { return PI * a * a; }
        double perimeter() { return 2.0 * PI * a; }
        void scale(double f) { a *= f; }
    }

    static final class Rect extends Shape {
        double a, b;
        Rect(double a, double b) { this.a = a; this.b = b; }
        double area() { return a * b; }
        double perimeter() { return 2.0 * (a + b); }
        void scale(double f) { a *= f; b *= f; }
    }

    static final class Tri extends Shape {
        double a, b, c;
        Tri(double a, double b, double c) { this.a = a; this.b = b; this.c = c; }
        double area() {
            double h = (a + b + c) * 0.5;
            return Math.sqrt(h * (h - a) * (h - b) * (h - c));
        }
        double perimeter() { return a + b + c; }
        void scale(double f) { a *= f; b *= f; c *= f; }
    }

    static Shape shape(int k) {
        if (k % 3 == 0) return new Circle(1.0 + (double) (k % 17) * 0.25);
        if (k % 3 == 1) return new Rect(1.0 + (double) (k % 13) * 0.5, 2.0 + (double) (k % 7) * 0.25);
        double t = (double) (k % 5) * 0.5;
        return new Tri(3.0 + t, 4.0 + t, 5.0 + t);
    }

    public static void main(String[] args) {
        Shape[] ss = new Shape[COUNT];
        for (int k = 0; k < COUNT; k++) ss[k] = shape(k);
        double acc = 0.0;
        for (int p = 0; p < PASSES; p++) {
            for (Shape s : ss) {
                acc = acc + s.area();
                acc = acc + s.perimeter();
            }
            double f = p % 2 == 0 ? 1.25 : 0.8;
            for (Shape s : ss) s.scale(f);
        }
        System.out.println("check " + (long) Math.floor(acc));
    }
}
