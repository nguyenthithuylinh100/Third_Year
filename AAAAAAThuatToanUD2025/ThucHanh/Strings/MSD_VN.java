import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;

public class MSD_VN {
    private static final int BITS_PER_BYTE = 8;
    private static final int CUTOFF = 15;   // Ngưỡng chuyển sang Insertion Sort
    private static String[] aux;            // Mảng phụ trợ

    private MSD_VN() { }

    /**
     * Hàm sắp xếp chính cho mảng chuỗi dựa trên bảng chữ cái cụ thể.
     * * @param a Mảng chuỗi cần sắp xếp
     * @param alphabet Bảng chữ cái định nghĩa thứ tự (VD: Tiếng Việt)
     */
    public static void sort(String[] a, Alphabet alphabet) {
        int n = a.length;
        aux = new String[n];
        sort(a, 0, n-1, 0, alphabet);
    }

    // Hàm đệ quy MSD sort
    private static void sort(String[] a, int lo, int hi, int d, Alphabet alphabet) {
        // 1. Dùng Insertion Sort cho các mảng con nhỏ
        // Truyền alphabet vào để so sánh đúng ký tự tiếng việt
        if (hi <= lo + CUTOFF) {
            insertion(a, lo, hi, d, alphabet);
            return;
        }

        // 2. Tính toán tần suất
        int R = alphabet.radix();
        int[] count = new int[R+2]; // +2 để xử lý ký tự kết thúc chuỗi (-1)

        for (int i = lo; i <= hi; i++) {
            int c = charAt(a[i], d, alphabet);
            count[c+2]++;
        }

        // 3. Cộng dồn (Transform counts to indices)
        for (int r = 0; r < R+1; r++) {
            count[r+1] += count[r];
        }

        // 4. Phân phối (Distribute)
        for (int i = lo; i <= hi; i++) {
            int c = charAt(a[i], d, alphabet);
            aux[count[c+1]++] = a[i];
        }

        // 5. Sao chép lại (Copy back)
        for (int i = lo; i <= hi; i++) {
            a[i] = aux[i - lo];
        }

        // 6. Gọi đệ quy cho từng ký tự tiếp theo
        for (int r = 0; r < R; r++) {
            sort(a, lo + count[r], lo + count[r+1] - 1, d+1, alphabet);
        }
    }

    /**
     * Hàm Insertion Sort cải tiến để hỗ trợ Alphabet tùy chỉnh.
     * Đây là nơi sửa lỗi logic quan trọng nhất.
     */
    private static void insertion(String[] a, int lo, int hi, int d, Alphabet alphabet) {
        for (int i = lo; i <= hi; i++) {
            for (int j = i; j > lo && less(a[j], a[j-1], d, alphabet); j--) {
                exch(a, j, j-1);
            }
        }
    }

    /**
     * So sánh hai chuỗi bắt đầu từ vị trí d, dựa trên thứ tự của Alphabet.
     * Thay vì dùng v.compareTo(w), ta phải so sánh index trong alphabet.
     */
    private static boolean less(String v, String w, int d, Alphabet alphabet) {
        for (int i = d; i < Math.min(v.length(), w.length()); i++) {
            int idxV = alphabet.toIndex(v.charAt(i));
            int idxW = alphabet.toIndex(w.charAt(i));
            
            if (idxV < idxW) return true;
            if (idxV > idxW) return false;
        }
        return v.length() < w.length();
    }

    // Hoán đổi vị trí
    private static void exch(String[] a, int i, int j) {
        String temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    // Lấy index của ký tự tại vị trí d dựa trên bảng mã Alphabet
    private static int charAt(String s, int d, Alphabet alphabet) {
        if (d < s.length()) {
            return alphabet.toIndex(s.charAt(d));
        } else {
            return -1; // Ký tự ảo kết thúc chuỗi
        }
    }

    /**
     * Main method để kiểm thử (Unit Test)
     */
    public static void main(String[] args) {
        Alphabet vn = Alphabet.VIETNAMESE; 
        
        System.out.println("--- MSD_VN cho tên, họ đệm sinh viên ---");

        String[] names = {
           " Tú Nguyễn Văn",
            " Hằng Vũ Thị Thanh",
            " Hoàng Nguyễn Việt",
            " Linh Nguyễn Thị Thùy",
            " Lâm Lưu Tùng",
            " Mai Nguyễn Phạm Hoàng"
        };

        System.out.println("Trước khi sắp xếp:");
        printArray(names);

        MSD_VN.sort(names, vn);

        System.out.println("\nSau khi sắp xếp: ");
        printArray(names);
    }
    
    private static void printArray(String[] a) {
        for (String s : a) {
            System.out.print(s + " | ");
        }
        System.out.println();
    }
}