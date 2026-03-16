/******************************************************************************
 *  Compilation:  javac NFA_VN.java
 *  Execution:    java NFA_VN regexp text
 *  Dependencies: Stack.java Bag.java Digraph.java DirectedDFS.java
 *
 *  % java NFA_VN "(A*B|AC)D" AAAABD
 *  true
 *
 *  % java NFA_VN "(A*B|AC)D" AAAAC
 *  false
 *
 *  % java NFA_VN "(a|(bc)*d)*" abcbcd
 *  true
 *
 *  % java NFA_VN "(a|(bc)*d)*" abcbcbcdaaaabcbcdaaaddd
 *  true
 *
 *  Remarks
 *  -----------
 *  The following features are not supported:
 *    - The + operator
 *    - Multiway or
 *    - Metacharacters in the text
 *    - Character classes.
 *
 ******************************************************************************/

 

/**
 *  The {@code NFA_VN} class provides a data type for creating a
 *  <em>nondeterministic finite state automaton</em> (NFA_VN) from a regular
 *  expression and testing whether a given string is matched by that regular
 *  expression.
 *  It supports the following operations: <em>concatenation</em>,
 *  <em>closure</em>, <em>binary or</em>, and <em>parentheses</em>.
 *  It does not support <em>mutiway or</em>, <em>character classes</em>,
 *  <em>metacharacters</em> (either in the text or pattern),
 *  <em>capturing capabilities</em>, <em>greedy</em> or <em>relucantant</em>
 *  modifiers, and other features in industrial-strength implementations
 *  such as {@link java.util.regex.Pattern} and {@link java.util.regex.Matcher}.
 *  <p>
 *  This implementation builds the NFA_VN using a digraph and a stack
 *  and simulates the NFA_VN using digraph search (see the textbook for details).
 *  The constructor takes time proportional to <em>m</em>, where <em>m</em>
 *  is the number of characters in the regular expression.
 *  The <em>recognizes</em> method takes time proportional to <em>m n</em>,
 *  where <em>n</em> is the number of characters in the text.
 *  <p>
 *  For additional documentation,
 *  see <a href="https://algs4.cs.princeton.edu/54regexp">Section 5.4</a> of
 *  <i>Algorithms, 4th Edition</i> by Robert Sedgewick and Kevin Wayne.
 *
 *  @author Robert Sedgewick
 *  @author Kevin Wayne
 */
import java.text.Normalizer;


public class NFA_VN { 

    private Digraph graph;     // digraph of epsilon transitions
    private String regexp;     // regular expression
    private final int m;       // number of characters in regular expression
    private Alphabet alphabet;

    /**
     * Initializes the NFA_VN from the specified regular expression.
     *
     * @param  regexp the regular expression
     */
    public NFA_VN(String regexp, Alphabet alphabet) {
        // Chuẩn hóa Unicode cho Regex
        this.regexp = Normalizer.normalize(regexp, Normalizer.Form.NFC);
        this.alphabet = alphabet;
        this.m = this.regexp.length();
        Stack<Integer> ops = new Stack<Integer>(); 
        graph = new Digraph(m + 1); 
        
        for (int i = 0; i < m; i++) { 
            int lp = i; 
            // Xử lý dấu ( hoặc |
            if (this.regexp.charAt(i) == '(' || this.regexp.charAt(i) == '|') 
                ops.push(i); 
            else if (this.regexp.charAt(i) == ')') {
                int or = ops.pop(); 

                // Xử lý toán tử OR (|)
                if (this.regexp.charAt(or) == '|') { 
                    lp = ops.pop();
                    graph.addEdge(lp, or + 1);
                    graph.addEdge(or, i);
                }
                else if (this.regexp.charAt(or) == '(')
                    lp = or;
                else assert false;
            } 

            // Xử lý toán tử Closure (*) - Lặp 0 hoặc nhiều lần
            if (i < m - 1 && this.regexp.charAt(i + 1) == '*') { 
                graph.addEdge(lp, i + 1); 
                graph.addEdge(i + 1, lp); 
            } 
            
            if (this.regexp.charAt(i) == '(' || this.regexp.charAt(i) == '*' || this.regexp.charAt(i) == ')') 
                graph.addEdge(i, i + 1);
        }
        if (ops.size() != 0)
            throw new IllegalArgumentException("Invalid regular expression");
    } 

    public boolean recognizes(String txt) {
        DirectedDFS dfs = new DirectedDFS(graph, 0);
        Bag<Integer> pc = new Bag<Integer>();
        for (int v = 0; v < graph.V(); v++)
            if (dfs.marked(v)) pc.add(v);

        for (int i = 0; i < txt.length(); i++) {
            // Kiểm tra ký tự đặc biệt trong văn bản (NFA này không hỗ trợ metachar trong text)
            if (txt.charAt(i) == '*' || txt.charAt(i) == '|' || txt.charAt(i) == '(' || txt.charAt(i) == ')')
                throw new IllegalArgumentException("text contains the metacharacter '" + txt.charAt(i) + "'");

            Bag<Integer> match = new Bag<Integer>();
            for (int v : pc) {
                if (v == m) continue;
                char patternChar = regexp.charAt(v);
                char textChar = txt.charAt(i);
                
                // NFA cơ bản này hỗ trợ dấu chấm (.) là wildcard, hoặc khớp chính xác ký tự
                if (patternChar == textChar || patternChar == '.') {
                    match.add(v + 1);
                }
            }
            dfs = new DirectedDFS(graph, match); 
            pc = new Bag<Integer>();
            for (int v = 0; v < graph.V(); v++)
                if (dfs.marked(v)) pc.add(v);

            if (pc.size() == 0) return false;
        }

        for (int v : pc)
            if (v == m) return true;
        return false;
    }

    /**
     * Unit tests the {@code NFA_VN} data type.
     *
     * @param args the command-line arguments
     */
    public static void main(String[] args) {
        String regexp ="(xin *|chào *)*Linh";
    
        NFA_VN nfa = new NFA_VN(regexp, Alphabet.VIETNAMESE);

        String[] tests = {
            "xinchàoxinchàoLinh",
            "hello Linh",
            "xin hào Linh",
            "chào Linh",
            "Linh" // Trường hợp lặp 0 lần
        };

        for (String raw : tests) {
            // Chuẩn hóa trước khi đưa vào máy NFA
            String txt = Normalizer.normalize(raw, Normalizer.Form.NFC);
            boolean result = nfa.recognizes(txt);
            
            System.out.printf("'%s' -> %s\n", raw, result);
        }
    }

} 

/******************************************************************************
 *  Copyright 2002-2016, Robert Sedgewick and Kevin Wayne.
 *
 *  This file is part of algs4.jar, which accompanies the textbook
 *
 *      Algorithms, 4th edition by Robert Sedgewick and Kevin Wayne,
 *      Addison-Wesley Professional, 2011, ISBN 0-321-57351-X.
 *      http://algs4.cs.princeton.edu
 *
 *
 *  algs4.jar is free software: you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation, either version 3 of the License, or
 *  (at your option) any later version.
 *
 *  algs4.jar is distributed in the hope that it will be useful,
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with algs4.jar.  If not, see http://www.gnu.org/licenses.
 ******************************************************************************/
