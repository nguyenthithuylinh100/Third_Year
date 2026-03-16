import java.io.*;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.util.Scanner;

public class GREP_TenVN {

    private GREP_TenVN() { }

    // Hàm chuẩn hóa tiếng Việt
    private static String normalizeVN(String s) {
        if (s == null) return "";
        return Normalizer.normalize(s, Normalizer.Form.NFC).toLowerCase();
    }

    public static void main(String[] args) {
  
        if (args.length < 1) {
            return;
        }
        //Kiểm tra file và ép buộc đọc UTF-8
        File file = new File("tinyL_TenTV.txt");
        if (!file.exists()) {
            System.out.println("Lỗi: Không tìm thấy file " + file.getAbsolutePath());
            return;
        }

        // 3. Tạo Regex (Bao bọc bởi .*)
        String patternStr = normalizeVN(args[0]);
        String regexp = "(.*" + patternStr + ".*)";
        
        System.out.println("------------------------------------------------");
        System.out.println("Đang tìm kiếm: [" + args[0] + "]");
        System.out.println("Regex nội bộ : " + regexp);
        System.out.println("------------------------------------------------");

        try {
            // Khởi tạo NFA
            NFA_VN nfa = new NFA_VN(regexp, Alphabet.VIETNAMESE);
            
            // Dùng Scanner với StandardCharsets.UTF_8 để không bị lỗi font
            Scanner scanner = new Scanner(file, StandardCharsets.UTF_8.name());
            
            boolean foundAny = false;
            int lineCount = 0;

            while (scanner.hasNextLine()) {
                String line = scanner.nextLine();
                lineCount++;

                String normLine = normalizeVN(line);
                if (nfa.recognizes(normLine)) {
                    System.out.println("TÌM THẤY: " + line);
                    foundAny = true;
                }
            }
            scanner.close();

            if (!foundAny) {
                System.out.println("(Không tìm thấy kết quả nào)");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}