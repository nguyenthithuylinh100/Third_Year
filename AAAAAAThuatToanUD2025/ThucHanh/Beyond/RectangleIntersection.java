import java.util.LinkedList;
import java.util.Queue;
import java.io.*;
import java.util.Scanner;
import java.util.PriorityQueue;



public class RectangleIntersection {

    // Class đại diện cho một cặp chỉ số giao nhau (i, j)
    static class Pair {
        int i, j;
        public Pair(int i, int j) { this.i = i; this.j = j; }
        public String toString() { return "(" + i + ", " + j + ")"; }
    }

    // Class Sự kiện cho Plane Sweep
    static class Event implements Comparable<Event> {
        double x;
        int type; // +1: Bắt đầu (Cạnh trái), -1: Kết thúc (Cạnh phải)
        int rectID; // Chỉ số của hình chữ nhật trong mảng gốc

        public Event(double x, int type, int rectID) {
            this.x = x;
            this.type = type;
            this.rectID = rectID;
        }

        @Override
        public int compareTo(Event that) {
            if (this.x < that.x) return -1;
            if (this.x > that.x) return +1;
            // Nếu x bằng nhau, ưu tiên Bắt đầu (+1) trước Kết thúc (-1) 
            // để bắt trường hợp 2 hình chạm nhau cạnh kề cạnh.
            return Integer.compare(that.type, this.type); 
        }
    }

    // -----------------------------------------------------
    // THUẬT TOÁN TÌM GIAO CẮT
    // -----------------------------------------------------
    public static Queue<Pair> findIntersections(Interval2D[] rects) {
        PriorityQueue<Event> pq = new PriorityQueue<>();
        java.util.Queue<Pair> results = new java.util.LinkedList<>();

        // 1. Tạo sự kiện
        for (int i = 0; i < rects.length; i++) {
            // Lấy khoảng X
            Interval1D xInt = rects[i].getX(); 
            
            // Thêm sự kiện cạnh trái và cạnh phải
            pq.add(new Event(xInt.min(), 1, i));
            pq.add(new Event(xInt.max(), -1, i));
        }

        // 2. Quét mặt phẳng
        // IntervalST lưu trữ ID của hình chữ nhật (Integer)
        IntervalST<Integer> st = new IntervalST<>();

        while (!pq.isEmpty()) {
            Event e = pq.poll();
            
            // Lấy khoảng Y của hình chữ nhật hiện tại
            Interval1D yInt = rects[e.rectID].getY(); 

            if (e.type == 1) { 
                // --- SỰ KIỆN BẮT ĐẦU (Cạnh Trái) ---
                
                // Bước A: Tìm giao cắt với các đoạn đang có trong cây
                for (Integer id : st.intersects(yInt.min(), yInt.max())) {
                    // Nếu tìm thấy, nghĩa là rect[e.rectID] giao với rect[id]
                    results.add(new Pair(Math.min(e.rectID, id), Math.max(e.rectID, id)));
                }

                // Bước B: Thêm đoạn Y này vào cây
                st.put(yInt.min(), yInt.max(), e.rectID);
                
            } else {
                // --- SỰ KIỆN KẾT THÚC (Cạnh Phải) ---
                // Xóa đoạn Y này khỏi cây
                st.delete(yInt.min(), yInt.max());
            }
        }
        
        return results;
    }
    
    public static void main(String[] args) {
        
        String filename = "input_Rect.txt"; 
        
        try {
            Scanner scanner = new Scanner(new File(filename));
            int n = scanner.nextInt();
            Interval2D[] rects = new Interval2D[n];
            
            System.out.println("Đang đọc " + n + " hình chữ nhật...");
            for (int i = 0; i < n; i++) {
                double xMin = scanner.nextDouble();
                double xMax = scanner.nextDouble();
                double yMin = scanner.nextDouble();
                double yMax = scanner.nextDouble();
                
                Interval1D x = new Interval1D(xMin, xMax);
                Interval1D y = new Interval1D(yMin, yMax);
                rects[i] = new Interval2D(x, y); 
            }
            
            Queue<Pair> intersections = findIntersections(rects);
            
            System.out.println("Tìm thấy " + intersections.size() + " cặp giao nhau.");
            
            for (Pair p : intersections) {
                System.out.println("Giao cắt: Rect " + p.i + " và Rect " + p.j);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}