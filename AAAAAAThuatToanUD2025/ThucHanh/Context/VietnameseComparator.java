import java.util.Comparator;

public class VietnameseComparator implements Comparator<String> {
    private final Alphabet alpha;

    public VietnameseComparator(Alphabet alpha) {
        this.alpha = alpha;
    }

    @Override
    public int compare(String s1, String s2) {
        int n = Math.min(s1.length(), s2.length());
        for (int i = 0; i < n; i++) {
            int c1 = alpha.toIndex(s1.charAt(i));
            int c2 = alpha.toIndex(s2.charAt(i));
            if (c1 != c2) return c1 - c2;
        }
        return s1.length() - s2.length();
    }
}
