import java.io.*;
import java.util.*;
import java.io.FileInputStream;
import org.apache.poi.xwpf.usermodel.*;


public class Quick3Vietnamese {

    // Hàm ánh xạ ký tự sang số nguyên dựa trên Alphabet.VIETNAMESE
    private static int charAt(String s, int d) {
        if (d < s.length()) {
            char c = s.charAt(d);
            // Kiểm tra xem ký tự có trong bảng chữ cái không để tránh lỗi Crash
            if (Alphabet.VIETNAMESE.contains(c)) {
                return Alphabet.VIETNAMESE.toIndex(c);
            } else {
                // Nếu ký tự lạ (không có trong Alphabet), cho nó độ ưu tiên lớn nhất (xếp cuối)
                return Alphabet.VIETNAMESE.radix(); 
            }
        } else {
            return -1; // Hết chuỗi -> Nhỏ nhất
        }
    }

    public static void sort(String[] a) {
        List<String> list = Arrays.asList(a);
        Collections.shuffle(list);
        list.toArray(a);
        sort(a, 0, a.length - 1, 0);
    }

    // Quick Sort 3-Way đệ quy
    private static void sort(String[] a, int lo, int hi, int d) {
        if (hi <= lo) return;
        
        int lt = lo, gt = hi;
        int v = charAt(a[lo], d);
        int i = lo + 1;
        
        while (i <= gt) {
            int t = charAt(a[i], d);
            if (t < v) exch(a, lt++, i++);
            else if (t > v) exch(a, i, gt--);
            else i++;
        }

        sort(a, lo, lt - 1, d);
        if (v >= 0) sort(a, lt, gt, d + 1);
        sort(a, gt + 1, hi, d);
    }

    private static void exch(String[] a, int i, int j) {
        String temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }
    public static void main(String[] args) {
        List<String> names = new ArrayList<>();

        try (FileInputStream fis = new FileInputStream("hotensinhvien.docx")) {
            XWPFDocument document = new XWPFDocument(fis);
            for (XWPFParagraph para : document.getParagraphs()) {
                String text = para.getText().trim();
                if (!text.isEmpty()) {
                    names.add(text);
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        }

        // Chuyển list sang mảng để Quick3Vietnamese xử lý
        String[] arr = names.toArray(new String[0]);
        Quick3Vietnamese.sort(arr);

        System.out.println("Danh sách sau khi sắp xếp:");
        for (String name : arr) {
            System.out.println(name);
        }
    }
}
