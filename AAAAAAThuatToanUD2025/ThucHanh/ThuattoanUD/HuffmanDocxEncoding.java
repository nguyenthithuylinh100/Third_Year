import java.io.*;
import java.util.*;
import java.nio.file.Files;
import java.nio.file.Paths;

class HuffmanNode {
    Character ch; 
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

// So sánh theo tần suất (dùng cho PriorityQueue)
class NodeComparator implements Comparator<HuffmanNode> {
    public int compare(HuffmanNode x, HuffmanNode y) {
        return x.freq - y.freq;
    }
}

public class HuffmanDocxEncoding {

    // Duyệt cây để sinh mã Huffman
    public static void generateCodes(HuffmanNode root, String code, Map<Character, String> codes) {
        if (root == null) return;

        if (root.isLeaf()) { // Là lá (chứa ký tự)
            // Trường hợp đặc biệt: Nếu file chỉ có 1 loại ký tự (VD: "AAAA"), gán mã "0"
            codes.put(root.ch, code.length() > 0 ? code : "0");
            return;
        }
        generateCodes(root.left, code + "0", codes);
        generateCodes(root.right, code + "1", codes);
    }

    // Hàm hỗ trợ hiển thị ký tự đặc biệt (xuống dòng, tab, dấu cách) cho dễ nhìn
    public static String getSafeCharDisplay(Character ch) {
        if (ch == null) return "null";
        if (ch == '\n') return "\\n"; // Xuống dòng
        if (ch == '\r') return "\\r";
        if (ch == '\t') return "\\t"; // Tab
        if (ch == ' ')  return "Space"; // Dấu cách
        return String.valueOf(ch);
    }

    // In cây Huffman dạng text
    public static void printTree(HuffmanNode root, String prefix, boolean isLeft) {
        if (root == null) return;

        String display = (root.ch == null) ? "[" + root.freq + "]" 
                                           : "'" + getSafeCharDisplay(root.ch) + "' (" + root.freq + ")";

        System.out.println(prefix + (isLeft ? "├── " : "└── ") + display);

        printTree(root.left, prefix + (isLeft ? "│   " : "    "), true);
        printTree(root.right, prefix + (isLeft ? "│   " : "    "), false);
    }

    // Giải nén từ chuỗi bit
    public static String decode(HuffmanNode root, String encoded) {
        StringBuilder result = new StringBuilder();
        HuffmanNode node = root;

        for (char c : encoded.toCharArray()) {
            node = (c == '0') ? node.left : node.right;
            
            if (node.isLeaf()) { // Gặp lá
                result.append(node.ch);
                node = root; // Quay lại gốc để tìm ký tự tiếp theo
            }
        }
        return result.toString();
    }

    public static void main(String[] args) throws Exception {
        // 1. Đọc file
        String fileName = "docs_test.txt";
        File f = new File(fileName);

        String content = new String(Files.readAllBytes(Paths.get(fileName)), "UTF-8");
        System.out.println("Nội dung gốc:\n" + content);
        System.out.println("-----------------------------------");

        // 2. Đếm tần suất KÝ TỰ 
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

            // Node cha (internal node) có ký tự là null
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
        System.out.println("Cây Huffman (Ký tự - Tần suất):");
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

        // 8. Mã hóa toàn bộ nội dung
        StringBuilder encodedString = new StringBuilder();
        for (char c : content.toCharArray()) {
            encodedString.append(codes.get(c));
        }

        System.out.println("\nChuỗi bit đã mã hóa:");
        System.out.println(encodedString.toString());
        
        // Thống kê kích thước
        System.out.println("\nThống kê:");
        System.out.println("Kích thước gốc (8 bit/char): " + (content.length() * 8) + " bits");
        System.out.println("Kích thước nén: " + encodedString.length() + " bits");

        // 9. Giải mã để kiểm tra
        String decodedString = decode(root, encodedString.toString());
        System.out.println("\nKết quả giải mã:");
        System.out.println(decodedString);
        
        System.out.println("\nKiểm tra toàn vẹn: " + (content.equals(decodedString) ? "KHỚP" : "KHÔNG KHỚP"));
    }
}