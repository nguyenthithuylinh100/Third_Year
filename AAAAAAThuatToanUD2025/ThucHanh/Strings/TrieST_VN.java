import java.io.*;
import java.util.*;
import org.apache.poi.xwpf.usermodel.*;
import java.util.Queue;
import java.util.LinkedList;

// Import gói VnCoreNLP
import vn.pipeline.*;

public class TrieST_VN<Value> {
    private static class Node {
        Object val;
        ArrayList<Node> next;
        Node(int R) {
            next = new ArrayList<>(Collections.nCopies(R, null));
        }
    }

    private Node root;
    private int n;
    private final Alphabet alpha;

    public TrieST_VN(Alphabet alphabet) {
        this.alpha = alphabet;
        this.root = new Node(alpha.radix());
    }

    public int size() { return n; }
    public boolean isEmpty() { return size() == 0; }

    // thêm key vào trie
    public void put(String key, Value val) {
        if (key == null) throw new IllegalArgumentException("key null");
        if (val == null) {
            delete(key);
        } else {
            root = put(root, key, val, 0);
        }
    }

    private Node put(Node x, String key, Value val, int d) {
        if (x == null) x = new Node(alpha.radix());
        if (d == key.length()) {
            if (x.val == null) n++;
            x.val = val;
            return x;
        }
        char c = key.charAt(d);

        // bỏ qua ký tự không thuộc alphabet
        if (!alpha.contains(c)) {
            return put(x, key, val, d + 1);
        }

        int idx = alpha.toIndex(c);
        x.next.set(idx, put(x.next.get(idx), key, val, d + 1));
        return x;
    }

    // lấy giá trị theo key
    @SuppressWarnings("unchecked")
    public Value get(String key) {
        if (key == null) throw new IllegalArgumentException("key null");
        Node x = get(root, key, 0);
        if (x == null) return null;
        return (Value) x.val;
    }

    private Node get(Node x, String key, int d) {
        if (x == null) return null;
        if (d == key.length()) return x;
        char c = key.charAt(d);

        if (!alpha.contains(c)) {
            return get(x, key, d + 1);
        }

        int idx = alpha.toIndex(c);
        return get(x.next.get(idx), key, d + 1);
    }

    public boolean contains(String key) {
        return get(key) != null;
    }

    public void delete(String key) {
        if (key == null) throw new IllegalArgumentException("key null");
        root = delete(root, key, 0);
    }

    private Node delete(Node x, String key, int d) {
        if (x == null) return null;
        if (d == key.length()) {
            if (x.val != null) n--;
            x.val = null;
        } else {
            char c = key.charAt(d);
            if (!alpha.contains(c)) {
                return delete(x, key, d + 1);
            }
            int idx = alpha.toIndex(c);
            x.next.set(idx, delete(x.next.get(idx), key, d + 1));
        }

        if (x.val != null) return x;
        for (Node child : x.next) {
            if (child != null) return x;
        }
        return null;
    }

    // trả về tất cả keys
    public Iterable<String> keys() {
        return keysWithPrefix("");
    }

    // trả về tất cả keys với prefix cho trước
    public Iterable<String> keysWithPrefix(String prefix) {
        Queue<String> results = new LinkedList<>();
        Node x = get(root, prefix, 0);
        collect(x, new StringBuilder(prefix), results);
        return results;
    }

    @SuppressWarnings("unchecked")
    private void collect(Node x, StringBuilder prefix, Queue<String> results) {
        if (x == null) return;
        if (x.val != null) {
            // thêm nguyên prefix kể cả khoảng trắng
            results.add(prefix.toString());
        }
        for (int c = 0; c < alpha.radix(); c++) {
            char ch = alpha.toChar(c);
            prefix.append(ch);
            collect(x.next.get(c), prefix, results);
            prefix.deleteCharAt(prefix.length() - 1);
        }
}


    // ============== MAIN TEST =================
    public static void main(String[] args) {
    

        try {
            TrieST_VN<Integer> trie = new TrieST_VN<>(Alphabet.VIETNAMESE);

            // Đọc file docx
            FileInputStream fis = new FileInputStream("vanban.docx");
            XWPFDocument document = new XWPFDocument(fis);
            StringBuilder sb = new StringBuilder();
            for (XWPFParagraph para : document.getParagraphs()) {
                sb.append(para.getText()).append(" ");
            }
            document.close();
            fis.close();

            // Tokenize bằng VnCoreNLP
            String text = sb.toString();
            VnCoreNLP pipeline = new VnCoreNLP(new String[]{"wseg"});
            Annotation annotation = new Annotation(text);
            pipeline.annotate(annotation);

            int index = 0;
            for (Sentence s : annotation.getSentences()) {
                for (Word w : s.getWords()) {
                    String token = w.getForm().toLowerCase();
                    if (!token.isEmpty()) {
                        trie.put(token, index++);
                    }
                }
            }

            // Cho phép nhập để gợi ý
            Scanner sc = new Scanner(System.in);
            while (true) {
                System.out.print("\nNhập từ cần gợi ý (hoặc 'exit' để thoát): ");
                String input = sc.nextLine().trim().toLowerCase();
                if (input.equals("exit")) break;

                if (!trie.contains(input)) {
                    System.out.println("Từ mới, thêm vào Trie!");
                    trie.put(input, index++);
                }

                System.out.println("Các từ bắt đầu bằng \"" + input + "\":");
                for (String s : trie.keysWithPrefix(input)) {
                    System.out.println(" - " + s);
                }
            }
            sc.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
