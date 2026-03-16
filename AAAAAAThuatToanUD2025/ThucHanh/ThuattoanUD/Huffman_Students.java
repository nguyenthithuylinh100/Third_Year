import java.io.*;
import java.util.*;
import java.nio.file.Files;
import java.nio.file.Paths;

// Node cho Huffman theo ký tự
class HuffmanNode {
    Character ch; // Ký tự (null nếu là node trong - internal node)
    int freq;
    HuffmanNode left, right;

    HuffmanNode(Character ch, int freq) {
        this.ch = ch;
        this.freq = freq;
    }
    
    // Kiểm tra xem có phải là node lá không
    boolean isLeaf() {
        return left == null && right == null;
    }
}

// So sánh theo tần suất
class NodeComparator implements Comparator<HuffmanNode> {
    public int compare(HuffmanNode x, HuffmanNode y) {
        return x.freq - y.freq;
    }
}

public class Huffman_Students {

    // Duyệt cây để sinh mã Huffman cho từng KÝ TỰ
    public static void generateCodes(HuffmanNode root, String code, Map<Character, String> codes) {
        if (root == null) return;

        // Nếu là node lá (chứa ký tự)
        if (root.isLeaf()) { 
            codes.put(root.ch, code.length() > 0 ? code : "1"); // Trường hợp đặc biệt nếu file chỉ có 1 loại ký tự
            return;
        }
        generateCodes(root.left, code + "0", codes);
        generateCodes(root.right, code + "1", codes);
    }

    // In cây Huffman dạng text (Hỗ trợ hiển thị ký tự đặc biệt)
    public static void printTree(HuffmanNode root, String prefix, boolean isLeft) {
        if (root == null) return;

        String displayChar = "";
        if (root.ch != null) {
            if (root.ch == '\n') displayChar = "\\n";       // Hiển thị xuống dòng
            else if (root.ch == '\r') displayChar = "\\r";   // Hiển thị carriage return
            else if (root.ch == ' ') displayChar = "Space";  // Hiển thị dấu cách
            else displayChar = String.valueOf(root.ch);
        }

        System.out.println(prefix + (isLeft ? "├── " : "└── ") +
            (root.ch == null ? ("[" + root.freq + "]") : ("'" + displayChar + "' (" + root.freq + ")")));

        printTree(root.left, prefix + (isLeft ? "│   " : "    "), true);
        printTree(root.right, prefix + (isLeft ? "│   " : "    "), false);
    }

    // Giải nén từ chuỗi bit
    public static String decode(HuffmanNode root, String encoded) {
        StringBuilder result = new StringBuilder();
        HuffmanNode node = root;

        for (char c : encoded.toCharArray()) {
            node = (c == '0') ? node.left : node.right;
            
            if (node.isLeaf()) { // Gặp lá -> lấy ký tự
                result.append(node.ch);
                node = root; // Quay về gốc để tìm ký tự tiếp theo
            }
        }
        return result.toString();
    }

    // Hàm tiện ích để hiển thị ký tự đặc biệt trong bảng mã
    public static String getSafeCharDisplay(Character ch) {
        if (ch == '\n') return "\\n";
        if (ch == '\r') return "\\r";
        if (ch == '\t') return "\\t";
        if (ch == ' ')  return "Space";
        return String.valueOf(ch);
    }

    public static void main(String[] args) throws Exception {
        // 1. Đọc toàn bộ nội dung file (Giữ nguyên định dạng gốc bao gồm dấu cách, xuống dòng)
        String fileName = "students.txt";
        File f = new File(fileName);
        if(!f.exists()) {
             System.out.println("Lỗi: Không tìm thấy file " + fileName);
             return;
        }

        String content = new String(Files.readAllBytes(Paths.get(fileName)), "UTF-8");
        System.out.println("Nội dung gốc:\n" + content);
        System.out.println("--------------------------------------------------");

        // 2. Đếm tần suất KÝ TỰ (Character Frequency)
        Map<Character, Integer> freqMap = new HashMap<>();
        for (char c : content.toCharArray()) {
            freqMap.put(c, freqMap.getOrDefault(c, 0) + 1);
        }

        // 3. Tạo PriorityQueue
        PriorityQueue<HuffmanNode> pq = new PriorityQueue<>(new NodeComparator());
        for (Map.Entry<Character, Integer> entry : freqMap.entrySet()) {
            pq.add(new HuffmanNode(entry.getKey(), entry.getValue()));
        }

        // 4. Xây dựng cây Huffman
        if (pq.size() == 0) {
            System.out.println("File rỗng!");
            return;
        }

        while (pq.size() > 1) {
            HuffmanNode left = pq.poll();
            HuffmanNode right = pq.poll();

            // Node cha có ký tự là null, tần suất bằng tổng 2 con
            HuffmanNode merged = new HuffmanNode(null, left.freq + right.freq);
            merged.left = left;
            merged.right = right;

            pq.add(merged);
        }

        HuffmanNode root = pq.poll();

        // 5. Sinh bảng mã
        Map<Character, String> codes = new HashMap<>();
        generateCodes(root, "", codes);

        // 6. In cây Huffman
        System.out.println("Cây Huffman (Node lá hiển thị: 'Ký tự' (Tần suất)):");
        printTree(root, "", false);

        // 7. In bảng mã
        System.out.println("\nBảng mã Huffman (theo ký tự):");
        System.out.printf("%-10s %-10s %-10s\n", "Char", "Freq", "Code");
        System.out.println("------------------------------");
        for (Map.Entry<Character, String> entry : codes.entrySet()) {
            System.out.printf("%-10s %-10d %-10s\n", 
                getSafeCharDisplay(entry.getKey()), 
                freqMap.get(entry.getKey()), 
                entry.getValue());
        }

        // 8. Mã hóa toàn bộ văn bản
        StringBuilder encodedString = new StringBuilder();
        for (char c : content.toCharArray()) {
            encodedString.append(codes.get(c));
        }

        System.out.println("\nChuỗi bit đã mã hóa:");
        System.out.println(encodedString.toString());

        // Tính toán hiệu quả nén
        int originalBits = content.length() * 8; // Giả sử ASCII chuẩn là 8 bit (hoặc 16 bit cho Java char)
        int compressedBits = encodedString.length();
        System.out.println("\nThống kê:");
        System.out.println("Kích thước gốc (8-bit/char): " + originalBits + " bits");
        System.out.println("Kích thước nén: " + compressedBits + " bits");
        System.out.printf("Tỉ lệ nén: %.2f%%\n", (1.0 - (double)compressedBits/originalBits) * 100);

        // 9. Giải mã
        String decodedString = decode(root, encodedString.toString());
        System.out.println("\nKết quả giải mã:");
        System.out.println(decodedString);
        
        // Kiểm tra tính toàn vẹn
        System.out.println("\nKiểm tra toàn vẹn dữ liệu: " + (content.equals(decodedString) ? "KHỚP" : "KHÔNG KHỚP"));
    }
}