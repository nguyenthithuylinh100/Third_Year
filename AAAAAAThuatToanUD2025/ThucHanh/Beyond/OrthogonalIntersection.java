import java.util.*;
import java.io.*;

public class OrthogonalIntersection {   //giao lộ trực giao

    static class Segment {  //đoạn thẳng
        double x1, x2, y1, y2;
        boolean isHorizontal;

        public Segment(double val1, double val2, double val3, boolean isHorizontal) {
            if (isHorizontal) {
                // Nếu là ngang: val1=x1, val2=x2, val3=y
                this.x1 = val1; 
                this.x2 = val2; 
                this.y1 = val3; 
                this.y2 = val3;
                this.isHorizontal = true;
            } else {
                // Nếu là dọc: val1=x, val2=y1, val3=y2
                this.x1 = val1; 
                this.x2 = val1; 
                this.y1 = val2; 
                this.y2 = val3;
                this.isHorizontal = false;
            }
        }
        @Override
        public String toString() {
            return isHorizontal ? 
                   String.format("Ngang [x: %.1f -> %.1f, y: %.1f]", x1, x2, y1) : 
                   String.format("Dọc   [x: %.1f, y: %.1f -> %.1f]", x1, y1, y2);
        }
    }

    // Mô tả sự kiện (Event) cho thuật toán Plane Sweep
    static class Event implements Comparable<Event> {
        double x;           // Thời gian quét (hoành độ)
        int type;           // 0: Bắt đầu ngang, 1: Đoạn dọc, 2: Kết thúc ngang
        double y_low, y_high; // Phạm vi Y liên quan

        public Event(double x, int type, double y_low, double y_high) {
            this.x = x;
            this.type = type;
            this.y_low = y_low;
            this.y_high = y_high;
        }

        @Override
        public int compareTo(Event that) {
            // Ưu tiên x nhỏ hơn (quét từ trái sang phải)
            if (this.x < that.x) return -1;
            if (this.x > that.x) return +1;
            // Nếu x bằng nhau, thứ tự xử lý: Bắt đầu (0) -> Dọc (1) -> Kết thúc (2)
            return Integer.compare(this.type, that.type);
        }
    }

    public static void findIntersections(List<Segment> segments) {
        PriorityQueue<Event> pq = new PriorityQueue<>();

        // 1. Tạo sự kiện từ danh sách đoạn thẳng
        for (Segment seg : segments) {
            if (seg.isHorizontal) {
                // Đoạn ngang sinh ra 2 sự kiện: Bắt đầu và Kết thúc
                pq.add(new Event(seg.x1, 0, seg.y1, seg.y1)); // Start
                pq.add(new Event(seg.x2, 2, seg.y1, seg.y1)); // End
            } else {
                // Đoạn dọc sinh ra 1 sự kiện truy vấn
                pq.add(new Event(seg.x1, 1, seg.y1, seg.y2));
            }
        }

        // 2. Chạy đường quét (Plane Sweep)
        BST<Double, Integer> st = new BST<>(); // Cây BST chứa các y hiện hành

        while (!pq.isEmpty()) {
            Event e = pq.poll(); // Lấy sự kiện có x nhỏ nhất

            if (e.type == 0) { 
                // Bắt đầu đoạn ngang -> Thêm y vào BST
                st.put(e.y_low, 1); // Value là dummy, ta chỉ cần Key
            } 
            else if (e.type == 2) { 
                // Kết thúc đoạn ngang -> Xóa y khỏi BST
                st.delete(e.y_low);
            } 
            else if (e.type == 1) { 
                // Gặp đoạn dọc -> Tìm tất cả y trong cây nằm giữa [y_low, y_high]
                // Dùng phương thức search(lo, hi) trong BST
                Iterable<Double> intersections = st.keys(e.y_low, e.y_high); 
                
                for (Double y : intersections) {
                    System.out.println("Giao điểm tại: (" + e.x + ", " + y + ")");
                }
            }
        }
    }
        //VD 1. Các đoạn ngang (Horizontal)
        // Đoạn H1: y=5, x đi từ 1 đến 10
        //lines.add(new Segment(1, 10, 5, true)); 
        // VD 2. Các đoạn dọc (Vertical)
        // Đoạn V1: x=4, y đi từ 2 đến 9 
        //lines.add(new Segment(4, 2, 9, false)); 
    public static void main(String[] args) {
        
        /*Scanner sc = new Scanner(System.in);

        System.out.print("Nhập n đoạn ngang n = ");
        int n = sc.nextInt();
        
        System.out.print("Nhập m đoạn dọc m = ");
        int m = sc.nextInt();
        
        List<Segment> lines = new ArrayList<>();
        
        int count = 0;
        while (count < n) {
            System.out.print("Nhập tọa độ y của đoạn ngang y = ");
            double y = sc.nextDouble();
        
            System.out.print("Nhập tọa độ x1 của đoạn ngang x1 = ");
            double x1 = sc.nextDouble();
        
            System.out.print("Nhập tọa độ x2 của đoạn ngang x2 = ");
            double x2 = sc.nextDouble();
        
            lines.add(new Segment(x1, x2, y, true));
        
            count++;
        }

        int count2 = 0;
        while (count2 < m) {
            System.out.print("Nhập tọa độ x của đoạn dọc x = ");
            double x = sc.nextDouble();
        
            System.out.print("Nhập tọa độ y1 của đoạn dọc y1 = ");
            double y1 = sc.nextDouble();
        
            System.out.print("Nhập tọa độ y2 của đoạn dọc y2 = ");
            double y2 = sc.nextDouble();
        
            lines.add(new Segment(x, y1, y2, false));
        
            count2++;
        }*/
        
        List<Segment> lines = new ArrayList<>();

        try {
            Scanner sc = new Scanner(new File("input.txt"));

            int n = sc.nextInt(); // số đoạn ngang
            int m = sc.nextInt(); // số đoạn dọc

            // Đọc n đoạn ngang
            for (int i = 0; i < n; i++) {        
                double x1 = sc.nextDouble();
                double x2 = sc.nextDouble();
                double y  = sc.nextDouble();

                lines.add(new Segment(x1, x2, y, true));
            }

            // Đọc m đoạn dọc
            for (int i = 0; i < m; i++) {
                double x  = sc.nextDouble();
                double y1 = sc.nextDouble();
                double y2 = sc.nextDouble();

                lines.add(new Segment(x, y1, y2, false));
            }

            sc.close();

        } catch (FileNotFoundException e) {
            System.out.println("Không tìm thấy file!");
            return;
        }
        
        System.out.println("Dữ liệu đầu vào:");
        for (Segment s : lines) {
            System.out.println(s);
        }
        System.out.println();

        findIntersections(lines);
    }
}