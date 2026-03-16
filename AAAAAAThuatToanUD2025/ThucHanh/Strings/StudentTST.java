import java.io.*;
import java.util.Scanner;

public class StudentTST {
    // TST triển khai cho Value kiểu Double
    private static class TST<Value> {
        private Node<Value> root;

        private static class Node<Value> {
            char c;
            Node<Value> left, mid, right;
            Value val;
        }

        public void put(String key, Value val) {
            if (key == null || key.length() == 0) 
                throw new IllegalArgumentException("Key rỗng");
            root = put(root, key, val, 0);
        }

        private Node<Value> put(Node<Value> x, String key, Value val, int d) {
            char c = key.charAt(d);
            if (x == null) {
                x = new Node<>();
                x.c = c;
            }
            if (c < x.c) x.left = put(x.left, key, val, d);
            else if (c > x.c) x.right = put(x.right, key, val, d);
            else if (d < key.length() - 1) x.mid = put(x.mid, key, val, d+1);
            else x.val = val;
            return x;
        }

        public Value get(String key) {
            if (key == null || key.length() == 0) 
                throw new IllegalArgumentException("Key rỗng");
            Node<Value> x = get(root, key, 0);
            return (x == null) ? null : x.val;
        }

        private Node<Value> get(Node<Value> x, String key, int d) {
            if (x == null) return null;
            char c = key.charAt(d);
            if (c < x.c) return get(x.left, key, d);
            else if (c > x.c) return get(x.right, key, d);
            else if (d < key.length() - 1) return get(x.mid, key, d+1);
            else return x;
        }
    }

     public static void main(String[] args) {
        try {
            // Đọc dữ liệu từ file
            Scanner fileScanner = new Scanner(new File("sinhvien.txt"));
            TST<Double> st = new TST<>();

            while (fileScanner.hasNextLine()) {
                String[] parts = fileScanner.nextLine().split("_");
                if (parts.length == 2) {
                    st.put(parts[0].trim().toLowerCase(), Double.parseDouble(parts[1].trim()));
                }
            }
            fileScanner.close();

            // Đọc input từ bàn phím (Scanner khác)
            Scanner input = new Scanner(System.in);
            while (true) {
                System.out.print("Nhập họ tên (hoặc 'exit' để thoát): ");
                if (!input.hasNextLine()) break;
                String query = input.nextLine().trim().toLowerCase();

                if (query.equalsIgnoreCase("exit")) break;

                Double gpa = st.get(query);
                if (gpa != null) {
                    System.out.println("Điểm của " + query + " là " + gpa);
                } else {
                    System.out.println("Không tìm thấy sinh viên " + query);
                }
            }
            input.close();
        } catch (FileNotFoundException e) {
            System.out.println("❌ Không tìm thấy file sinhvien.txt");
        }
    }
}