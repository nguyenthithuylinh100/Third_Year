import java.util.LinkedList;
import java.util.Queue;
import java.util.Scanner;
import java.io.File;

// IntervalST: Cây tìm kiếm khoảng
// Key ở đây được hiểu là các khoảng Interval1D
// Value là giá trị đi kèm (tên đoạn thẳng,...)
public class IntervalST<Value> {

    private Node root;

    // Lớp Node của BST (bổ sung biến max)
    private class Node {
        Interval1D interval; // Khóa: Đoạn [min, max]
        Value value;         
        Node left, right;    
        double max;          // QUAN TRỌNG: Điểm cuối lớn nhất trong cây con gốc tại Node này

        Node(Interval1D interval, Value value) {
            this.interval = interval;
            this.value = value;
            this.max = interval.max();
        }
    }

    // Lấy giá trị max của một node (xử lý trường hợp null)
    private double max(Node x) {
        if (x == null) return Double.NEGATIVE_INFINITY;
        return x.max;
    }

    // Cập nhật biến max cho node x sau khi thêm/sửa con
    private void fixMax(Node x) {
        if (x == null) return;
        // Max của node x 
        x.max = Math.max(x.interval.max(), Math.max(max(x.left), max(x.right)));
    }

    // -----------------------------------------------------
    // PHƯƠNG THỨC PUT (SET) - THÊM ĐOẠN VÀO CÂY
    // -----------------------------------------------------
    public void put(double min, double max, Value value) {
        Interval1D interval = new Interval1D(min, max);
        root = put(root, interval, value);
    }

    private Node put(Node x, Interval1D interval, Value value) {
        if (x == null) return new Node(interval, value);

        // So sánh theo quy tắc BST: Dùng điểm đầu (min) để so sánh
        int cmp = Double.compare(interval.min(), x.interval.min());

        if (cmp < 0) {
            x.left = put(x.left, interval, value);
        } else if (cmp > 0) {
            x.right = put(x.right, interval, value);
        } else {
            // Nếu trùng min, ta so sánh tiếp max hoặc ghi đè
            // Cập nhật value nếu trùng hoàn toàn
            if (Double.compare(interval.max(), x.interval.max()) == 0) {
                x.value = value; 
            } else {
                // Nếu min bằng nhau nhưng max khác nhau, đưa sang phải
                x.right = put(x.right, interval, value);
            }
        }

        //Cập nhật lại max trên đường quay lui đệ quy
        fixMax(x);
        
        return x;
    }

    // -----------------------------------------------------
    // PHƯƠNG THỨC GET - LẤY GIÁ TRỊ CỦA MỘT KHOẢNG
    // -----------------------------------------------------
    public Value get(double min, double max) {
        Interval1D interval = new Interval1D(min, max);
        return get(root, interval);
    }

    private Value get(Node x, Interval1D interval) {
        if (x == null) return null;
        int cmp = Double.compare(interval.min(), x.interval.min());
        
        if (cmp < 0) return get(x.left, interval);
        else if (cmp > 0) return get(x.right, interval);
        else {
             if (Double.compare(interval.max(), x.interval.max()) == 0) return x.value;
             else return get(x.right, interval);
        }
    }

    // -----------------------------------------------------
    // PHƯƠNG THỨC INTERSECT (TÌM GIAO CẮT)
    // -----------------------------------------------------
    
    // Trả về tất cả các giá trị (Value) có đoạn giao với [lo, hi]
    public Iterable<Value> intersects(double lo, double hi) {
        Interval1D query = new Interval1D(lo, hi);
        Queue<Value> queue = new LinkedList<>(); 
        search(root, query, queue);
        return queue;
    }

    private void search(Node x, Interval1D query, Queue<Value> queue) {
        if (x == null) return;

        // Kiểm tra giao cắt với node hiện tại
        if (x.interval.intersects(query)) {
            queue.add(x.value);
        }

        // Quyết định đi sang Trái hay Phải (Logic Cắt tỉa)
        
        // Nếu nhánh trái có khả năng chứa đoạn giao cắt
        // Điều kiện: Node con trái không null VÀ max của nhánh trái >= điểm đầu của query
        if (x.left != null && x.left.max >= query.min()) {
            search(x.left, query, queue);
        }

        // Nếu nhánh phải có khả năng chứa đoạn giao cắt
        // Điều kiện: Node con phải không null VÀ điểm đầu của nhánh phải <= điểm cuối của query
        // (Vì cây sắp xếp theo min, nếu min của nhánh phải đã lớn hơn query.max thì không cần tìm nữa)
        if (x.right != null && x.interval.min() <= query.max()) {
        search(x.right, query, queue);
    }           
    }
    // -----------------------------------------------------
    // PHƯƠNG THỨC DELETE (XÓA ĐOẠN) - CẦN CHO CÂU 34
    // -----------------------------------------------------
    public void delete(double min, double max) {
        Interval1D interval = new Interval1D(min, max);
        root = delete(root, interval);
    }

    private Node delete(Node x, Interval1D interval) {
        if (x == null) return null;

        int cmp = Double.compare(interval.min(), x.interval.min());
        if (cmp < 0) x.left = delete(x.left, interval);
        else if (cmp > 0) x.right = delete(x.right, interval);
        else {
            // Tìm thấy nút cần xóa (khớp min)
            // Xử lý 3 trường hợp xóa trong BST
            if (x.right == null) return x.left;
            if (x.left == null) return x.right;
            
            Node t = x;
            x = min(t.right); // Lấy nút nhỏ nhất bên phải thế vào
            x.right = deleteMin(t.right);
            x.left = t.left;
        }
        
        // Cập nhật lại max sau khi xóa
        fixMax(x);
        return x;
    }

    // Các hàm bổ trợ cho việc xóa
    private Node min(Node x) {
        if (x.left == null) return x;
        return min(x.left);
    }

    private Node deleteMin(Node x) {
        if (x.left == null) return x.right;
        x.left = deleteMin(x.left);
        fixMax(x);
        return x;
    }

   public static void main(String[] args) {
        IntervalST<String> st = new IntervalST<>();
        String filename = "input_IntervalST.txt"; 

        try {
            File file = new File(filename);
            Scanner scanner = new Scanner(file);
            System.out.println ("Các đoạn cần xét:");
            //ĐỌC DỮ LIỆU => DỰNG CÂY
            if (scanner.hasNextInt()) {
                int n = scanner.nextInt(); // Đọc số lượng đoạn

                for (int i = 0; i < n; i++) {
                    double min = scanner.nextDouble();
                    double max = scanner.nextDouble();
                    String label = scanner.next(); // Đọc tên đoạn
                    
                    st.put(min, max, label);
                    System.out.println(label+" [ " +min+ " , "+max+ " ]");
                }
            }

            //THỰC HIỆN TRUY VẤN
            if (scanner.hasNextInt()) {
                int m = scanner.nextInt(); // Đọc số lượng truy vấn
                System.out.println("Thực hiện " + m + " truy vấn kiểm tra giao cắt:");

                for (int i = 0; i < m; i++) {
                    double qLo = scanner.nextDouble();
                    double qHi = scanner.nextDouble();

                    System.out.println("Truy vấn các đoạn giao với [" + qLo + ", " + qHi + "]:");
                    
                    int count = 0;
                    for (String s : st.intersects(qLo, qHi)) {
                        System.out.println("-> Tìm thấy: " + s);
                        count++;
                    }
                    if (count == 0) System.out.println("-> Không tìm thấy đoạn nào.");
                }
            }

            scanner.close();

        } catch (java.io.FileNotFoundException e) {
            System.out.println("LỖI: Không tìm thấy file '" + filename);
            e.printStackTrace();
        }
    }
}