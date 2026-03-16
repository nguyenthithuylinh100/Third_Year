import java.io.*;
import java.util.*;

public class StudentGradesTST {
    // ==================== TST Generic ====================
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
            key = key.toLowerCase();  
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
            key = key.toLowerCase(); 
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

    // ==================== Main ====================
    public static void main(String[] args) throws FileNotFoundException {
        // TST cấp 1: mã sinh viên -> bảng điểm (TST<Double>)
        TST<TST<Double>> students = new TST<>();

        // Đọc file: mỗi dòng có dạng: MaSV_MonHoc_Diem
        // Ví dụ: SV01_Toán_8.5
        Scanner fileScanner = new Scanner(new File("sinhvien_monhoc.txt"));
        while (fileScanner.hasNextLine()) {
            String[] parts = fileScanner.nextLine().split("_");
            if (parts.length == 3) {
                String maSV = parts[0];
                String mon = parts[1];
                double diem = Double.parseDouble(parts[2]);

                // Nếu SV chưa có bảng điểm thì tạo mới
                TST<Double> gradeTable = students.get(maSV);
                if (gradeTable == null) {
                    gradeTable = new TST<>();
                    students.put(maSV, gradeTable);
                }

                // Thêm môn học + điểm
                gradeTable.put(mon, diem);
            }
        }
        fileScanner.close();

        // Nhập từ bàn phím
        Scanner input = new Scanner(System.in);
        while (true) {
            System.out.print("Nhập mã SV (hoặc 'exit'): ");
            String ma = input.nextLine().trim();
            
            if (ma.equalsIgnoreCase("exit")) break;

            TST<Double> gradeTable = students.get(ma);
            if (gradeTable == null) {
                System.out.println("Không tìm thấy SV " + ma);
                continue;
            }

            System.out.print("Nhập tên môn học: ");
            String mon = input.nextLine().trim();

            Double diem = gradeTable.get(mon);
            if (diem != null) {
                System.out.println("Điểm " + mon + " của " + ma + " là " + diem);
            } else {
                System.out.println("Không tìm thấy môn " + mon);
            }
        }
        input.close();
    }
}
