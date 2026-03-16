import vn.pipeline.VnCoreNLP;
import vn.pipeline.Annotation;
import vn.pipeline.Sentence;
import vn.pipeline.Word;

import java.util.ArrayList;
import java.util.List;

public class VNTokenizer {
    private static VnCoreNLP pipeline;

    static {
        try {
            // CHỈ cần word segmentation; cần thêm "pos","ner" thì bỏ vô mảng này
            String[] annotators = {"wseg"};
            pipeline = new VnCoreNLP(annotators); // <-- NHẬN String[]
        } catch (Exception e) {
            // Nếu vào đây thường là do chưa add JAR hoặc thiếu thư mục models/
            e.printStackTrace();
        }
    }

    /** Trả về danh sách token (giữ nguyên 'học_sinh' như VnCoreNLP) */
    public static List<String> tokenize(String text) {
        List<String> tokens = new ArrayList<String>();
        try {
            Annotation ann = new Annotation(text);
            pipeline.annotate(ann);

            List<Sentence> sents = ann.getSentences();
            for (int i = 0; i < sents.size(); i++) {
                Sentence s = sents.get(i);
                List<Word> words = s.getWords(); // KHÔNG dùng getTokens()
                for (int j = 0; j < words.size(); j++) {
                    tokens.add(words.get(j).getForm()); // KHÔNG có getText(), dùng getForm()
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return tokens;
    }

    /** Chuẩn hoá thành 1 chuỗi đã tách từ (các token cách nhau bởi khoảng trắng) */
    public static String tokenizeToString(String text) {
        List<String> toks = tokenize(text);
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < toks.size(); i++) {
            if (i > 0) sb.append(' ');
            sb.append(toks.get(i));
        }
        return sb.toString();
    }
}
