/******************************************************************************
 *  Compilation:  javac BTree_DSSV.java
 *  Execution:    java BTree_DSSV
 *  Dependencies: StdOut.java
 *
 *  B-tree.
 *
 *  Limitations
 *  -----------
 *   -  Assumes M is even and M >= 4
 *   -  should b be an array of children or list (it would help with
 *      casting to make it a list)
 *
 ******************************************************************************/

 

/**
 *  The {@code BTree_DSSV} class represents an ordered symbol table of generic
 *  key-value pairs.
 *  It supports the <em>put</em>, <em>get</em>, <em>contains</em>,
 *  <em>size</em>, and <em>is-empty</em> methods.
 *  A symbol table implements the <em>associative array</em> abstraction:
 *  when associating a value with a key that is already in the symbol table,
 *  the convention is to replace the old value with the new value.
 *  Unlike {@link java.util.Map}, this class uses the convention that
 *  values cannot be {@code null}setting the
 *  value associated with a key to {@code null} is equivalent to deleting the key
 *  from the symbol table.
 *  <p>
 *  This implementation uses a B-tree. It requires that
 *  the key type implements the {@code Comparable} interface and calls the
 *  {@code compareTo()} and method to compare two keys. It does not call either
 *  {@code equals()} or {@code hashCode()}.
 *  The <em>get</em>, <em>put</em>, and <em>contains</em> operations
 *  each make log<sub><em>m</em></sub>(<em>n</em>) probes in the worst case,
 *  where <em>n</em> is the number of key-value pairs
 *  and <em>m</em> is the branching factor.
 *  The <em>size</em>, and <em>is-empty</em> operations take constant time.
 *  Construction takes constant time.
 *  <p>
 *  For additional documentation, see
 *  <a href="https://algs4.cs.princeton.edu/62btree">Section 6.2</a> of
 *  <i>Algorithms, 4th Edition</i> by Robert Sedgewick and Kevin Wayne.
 */
import java.util.Comparator;

public class BTree_DSSV<Key, Value> {
    private static final int M = 4; // B-tree order

    private Node root;       // root of the B-tree
    private int height;      // height of the B-tree
    private int n;           // number of key-value pairs
    private final Comparator<Key> comparator; // dùng comparator

    // helper B-tree node data type
    private static final class Node {
        private int m;                            // number of children
        private Entry[] children = new Entry[M];  // array of children
        private Node(int k) { m = k; }
    }

    // internal nodes: only use key and next
    // external nodes: only use key and value
    private static class Entry {
        private Comparable key;
        private final Object val;
        private Node next;
        public Entry(Comparable key, Object val, Node next) {
            this.key = key;
            this.val = val;
            this.next = next;
        }
    }

    // constructor
    public BTree_DSSV(Comparator<Key> comparator) {
        this.comparator = comparator;
        root = new Node(0);
    }

    // return number of key-value pairs in the B-tree
    public int size() { return n; }

    // return height of B-tree
    public int height() { return height; }

    // search
    public Value get(Key key) { return search(root, key, height); }

    private Value search(Node x, Key key, int ht) {
        Entry[] children = x.children;

        if (ht == 0) {
            for (int j = 0; j < x.m; j++) {
                if (eq(key, (Key)children[j].key)) return (Value) children[j].val;
            }
        } else {
            for (int j = 0; j < x.m; j++) {
                if (j+1 == x.m || less(key, (Key)children[j+1].key))
                    return search(children[j].next, key, ht-1);
            }
        }
        return null;
    }

    // insert
    public void put(Key key, Value val) {
        Node u = insert(root, key, val, height);
        n++;
        if (u == null) return;

        // need to split root
        Node t = new Node(2);
        t.children[0] = new Entry(root.children[0].key, null, root);
        t.children[1] = new Entry(u.children[0].key, null, u);
        root = t;
        height++;
    }

    private Node insert(Node h, Key key, Value val, int ht) {
        int j;
        Entry t = new Entry((Comparable) key, val, null);

        if (ht == 0) {
            for (j = 0; j < h.m; j++) {
                if (less(key, (Key) h.children[j].key)) break;
            }
        } else {
            for (j = 0; j < h.m; j++) {
                if (j+1 == h.m || less(key, (Key) h.children[j+1].key)) {
                    Node u = insert(h.children[j++].next, key, val, ht-1);
                    if (u == null) return null;
                    t.key = u.children[0].key;
                    t.next = u;
                    break;
                }
            }
        }

        for (int i = h.m; i > j; i--)
            h.children[i] = h.children[i-1];
        h.children[j] = t;
        h.m++;
        if (h.m < M) return null;
        else return split(h);
    }

    private Node split(Node h) {
        Node t = new Node(M/2);
        h.m = M/2;
        for (int j = 0; j < M/2; j++)
            t.children[j] = h.children[M/2+j];
        return t;
    }

    // comparison helpers
    private boolean less(Key k1, Key k2) {
        return comparator.compare(k1, k2) < 0;
    }
    private boolean eq(Key k1, Key k2) {
        return comparator.compare(k1, k2) == 0;
    }

    // for debugging
    public String toString() {
        return toString(root, height, "") + "\n";
    }

    private String toString(Node h, int ht, String indent) {
        StringBuilder s = new StringBuilder();
        Entry[] children = h.children;

        if (ht == 0) {
            for (int j = 0; j < h.m; j++) {
                s.append(indent + children[j].key + " " + children[j].val + "\n");
            }
        } else {
            for (int j = 0; j < h.m; j++) {
                if (j > 0) s.append(indent + "(" + children[j].key + ")\n");
                s.append(toString(children[j].next, ht-1, indent + "     "));
            }
        }
        return s.toString();
    }


    /**
     * Unit tests the {@code BTree_DSSV} data type.
     *
     * @param args the command-line arguments
     */
    public static void main(String[] args) {
        
        
        BTree_DSSV<String, Float> st =  new BTree_DSSV<>(new VietnameseComparator(Alphabet.VIETNAMESE));

        st.put("An", 6.5f);
        st.put("Anh", 8f);
        st.put("Ánh", 5f);
        st.put("Ba", 7f);
        st.put("Bình", 9f);
        st.put("Bích", 5.5f);
        st.put("Lan", 6.5f);
        st.put("Lân", 6f);
        st.put("Quang", 10f);
        st.put("Quảng", 9f);
        st.put("Quỳnh", 10f);
        st.put("Quân", 2f);
        st.put("Thái", 0f);
        st.put("Thành", 6f);
        st.put("Thắng", 1f);
        st.put("Thông", 4.5f);

   

        StdOut.println("size:    " + st.size());
        StdOut.println("height:  " + st.height());
        StdOut.println(st);
        StdOut.println();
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
