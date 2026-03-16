// Java Program to Construct K-D Tree
import java.util.Arrays;
import java.util.Scanner;
import java.util.List;
import java.util.ArrayList;
import java.io.FileNotFoundException;
import java.io.File;

class KDTree {
    // Dimension of the space
    private static final int K = 2;

    static class Node {
        int[] point; // Array to store k dimensional point
        Node left, right; // Left and right child

        public Node(int[] arr)
        {
            // Copy the point array
            this.point = Arrays.copyOf(arr, K);
            // Initialize children
            this.left = this.right = null;
        }
    }

    Node root; // Root of the K-D Tree

    KDTree()
    {
        root = null; // Initialize the root
    }

    // Recursive method to insert a new point in the subtree
    // rooted with the given node
    Node insertRec(Node root, int[] point, int depth)
    {
        // Base case: If the tree is empty, return a new
        // node
        if (root == null) {
            return new Node(point);
        }

        // Calculate current dimension (cd) of comparison
        int cd = depth % K;

        // Compare the new point with the root on current
        // dimension and decide the left or right subtree
        if (point[cd] < root.point[cd]) {
            root.left
                = insertRec(root.left, point, depth + 1);
        }
        else {
            root.right
                = insertRec(root.right, point, depth + 1);
        }

        return root;
    }

    // Method to insert a new point in the K-D Tree
    void insert(int[] point)
    {
        root = insertRec(root, point, 0);
    }

    // Recursive method to search a point in the subtree
    // rooted with the given node
    boolean searchRec(Node root, int[] point, int depth)
    {
        // Base case: The tree is empty or the point is
        // present at root
        if (root == null) {
            return false;
        }
        if (Arrays.equals(root.point, point)) {
            return true;
        }

        // Calculate current dimension (cd)
        int cd = depth % K;

        // Compare the point with the root on current
        // dimension and decide the left or right subtree
        if (point[cd] < root.point[cd]) {
            return searchRec(root.left, point, depth + 1);
        }
        else {
            return searchRec(root.right, point, depth + 1);
        }
    }

    // Method to search a point in the K-D Tree
    boolean search(int[] point)
    {
        return searchRec(root, point, 0);
    }

    // Recursive method for range search in the subtree
    // rooted with the given node
    void rangeSearchRec(Node root, int[] lower, int[] upper,
                        int depth)
    {
        if (root == null) {
            return;
        }

        // Check if the point of root is in range
        boolean inside = true;
        for (int i = 0; i < K; i++) {
            if (root.point[i] < lower[i]
                || root.point[i] > upper[i]) {
                inside = false;
                break;
            }
        }

        // If the point is in range, print it
        if (inside) {
            System.out.println(Arrays.toString(root.point));
        }

        // Calculate current dimension (cd)
        int cd = depth % K;

        // Check subtrees if they can have points within the
        // range
        if (lower[cd] <= root.point[cd]) {
            rangeSearchRec(root.left, lower, upper,
                           depth + 1);
        }
        if (upper[cd] >= root.point[cd]) {
            rangeSearchRec(root.right, lower, upper,
                           depth + 1);
        }
    }

    // Method for range search
    void rangeSearch(int[] lower, int[] upper)
    {
        rangeSearchRec(root, lower, upper, 0);
    }
    
    // -------------------------------------------------------------
    // PHẦN BỔ SUNG CHO NEAREST NEIGHBOR
    // -------------------------------------------------------------

    // Biến toàn cục lưu điểm gần nhất hiện tại tìm thấy
    private int[] bestNodePoint;
    private double bestDistanceSquared;

    /**
     * Hàm public để người dùng gọi
     * @param target Điểm mục tiêu cần tìm hàng xóm gần nhất
     * @return Tọa độ điểm gần nhất trong cây
     */
    public int[] nearest(int[] target) {
        if (root == null) return null;
        
        // Khởi tạo champion là null hoặc gốc
        bestNodePoint = null;
        bestDistanceSquared = Double.MAX_VALUE;
        
        // Bắt đầu đệ quy từ gốc
        nearestRec(root, target, 0);
        
        return bestNodePoint;
    }
    
    //Bổ sung Nearest Neighbor (Tìm điểm gần nhất)
    private void nearestRec(Node node, int[] target, int depth) {
        if (node == null) return;

        // 1. Tính khoảng cách từ target đến node hiện tại
        double d2 = distanceSquared(node.point, target);

        // 2. Cập nhật Champion nếu tìm thấy điểm gần hơn
        if (d2 < bestDistanceSquared) {
            bestDistanceSquared = d2;
            bestNodePoint = node.point;
        }

        // 3. Xác định hướng đi ưu tiên (Good side vs Bad side)
        // Trục so sánh - vách ngăn: chẵn là x, lẻ là y
        int axis = depth % K;
        
        Node goodSide, badSide;
        
        //Xác định target nằm bên phải hay trái vách ngăn
        // Nếu target nhỏ hơn node chia -> bên trái là bên tốt (khả năng cao chứa điểm gần nhất)
        if (target[axis] < node.point[axis]) {
            goodSide = node.left;
            badSide = node.right;
        } else {
            goodSide = node.right;
            badSide = node.left;
        }

        // 4. Luôn luôn tìm kiếm ở Good side trước
        nearestRec(goodSide, target, depth + 1);

        // 5. Quyết định có cần sang Bad side không? 
        // Tính khoảng cách từ target đến đường phân chia 
        // Khoảng cách này chỉ tính trên 1 trục (axis)
        double distToSplitLine = target[axis] - node.point[axis];
        
        // Nếu (khoảng cách đến đường phân chia)^2 < khoảng cách tốt nhất hiện tại
        // Nghĩa là vòng tròn bán kính "bestDistance" vẫn lấn sang bên kia -> Phải sang bên kia tìm tiếp
        if (distToSplitLine * distToSplitLine < bestDistanceSquared) {
            nearestRec(badSide, target, depth + 1);
        }
        // Ngược lại: Cắt tỉa! Không cần đi vào badSide.
    }

    // Hàm phụ trợ tính bình phương khoảng cách Euclide (tránh dùng Math.sqrt để tối ưu)
    private double distanceSquared(int[] p1, int[] p2) {
        double dx = p1[0] - p2[0];
        double dy = p1[1] - p2[1];
        return dx*dx + dy*dy;
    }

    
    public static void main(String[] args) {
        KDTree tree = new KDTree();
        
        /*
        // Nhập vào từ bàn phím
        Scanner scanner = new Scanner(System.in);
 
        System.out.print("Nhập số lượng điểm n = ");
        // Kiểm tra xem người dùng có nhập số không để tránh lỗi
        if (scanner.hasNextInt()) {
            int n = scanner.nextInt();
            
            // 2. Nhập tọa độ từng điểm
            System.out.println("Nhập tọa độ (x,y) cho " + n + " điểm:");
            for (int i = 0; i < n; i++) {
                System.out.print("Điểm " + (i + 1) + ": ");
                int x = scanner.nextInt();
                int y = scanner.nextInt();
                tree.insert(new int[]{x, y});
            }
            System.out.println("--> Đã thêm thành công " + n + " điểm vào cây.");
        } else {
            System.out.println("Lỗi: Vui lòng nhập một số nguyên hợp lệ.");
            return;
        }*/
        
        //đọc vào từ file
        String fileName = "input_KDTree.txt";
        
        try {
            File file = new File(fileName);
            Scanner scanner = new Scanner(file);

            // Đọc số lượng điểm n (dòng đầu tiên)
            if (scanner.hasNextInt()) {
                int n = scanner.nextInt();
                System.out.println("Đang đọc " + n + " điểm từ file '" + fileName );

                // 3. Đọc từng điểm tọa độ
                for (int i = 0; i < n; i++) {
                    int x = scanner.nextInt();
                    int y = scanner.nextInt();
                    tree.insert(new int[]{x, y});
                }
                System.out.println("--> Đã nạp dữ liệu thành công!\n");
            }
            
            scanner.close();
        }
        catch (FileNotFoundException e) {
            // Xử lý lỗi nếu không tìm thấy file
            System.out.println("LỖI: Không tìm thấy file '" + fileName + "'");
            e.printStackTrace();
        }
        // --- Test a: Range Search ---
        System.out.println("\nTìm các điểm trong hình chũ nhật bắt đầu từ góc dưới bên trái [0,0] -> góc trên bên phải [10,10]:");
        int[] lower = { 0, 0 };
        int[] upper = { 10, 10 };
        tree.rangeSearch(lower, upper);

        // --- Test b: Nearest Neighbor ---
        System.out.println("\nNhập tọa độ điểm đích để tìm hàng xóm gần nhất:");
        System.out.print("Nhập lần lượt tọa độ x và y: ");
        Scanner scanner = new Scanner(System.in);
        if (scanner.hasNextInt()) {
            int tx = scanner.nextInt();
            int ty = scanner.nextInt();
            int[] target = {tx, ty};
            
            int[] nearest = tree.nearest(target);
            
            if (nearest != null) {
                System.out.println("-> Điểm gần nhất với [" + tx + ", " + ty + "] là: " + Arrays.toString(nearest));
                double dist = Math.sqrt(Math.pow(tx - nearest[0], 2) + Math.pow(ty - nearest[1], 2));
                System.out.printf("-> Khoảng cách: %.2f\n", dist);
            } else {
                System.out.println("Cây rỗng, không tìm thấy điểm nào.");
            }
        }
        
        scanner.close();
    }
}