package com.prismraw.camera;

import java.util.*;

// The host gate has no Android JSON runtime. Bound nesting and value count independently
// of file size, including ignored fields. Preserve integral nanoseconds exactly.
final class BoundedJson {
    private static void check(boolean ok) {
        if (!ok) throw new IllegalArgumentException("Invalid JSON");
    }
    final String text;
    int pos,remaining=4096;
    BoundedJson(String text) { this.text=text; }

    Map<?,?> document() {
        Map<?,?> record=(Map<?,?>)value(0);
        space();
        check(record!=null && pos==text.length());
        return record;
    }

    private void space() {
        while (pos<text.length() && " \t\n\r".indexOf(text.charAt(pos))>=0) pos++;
    }

    private boolean take(char ch) {
        if (pos>=text.length() || text.charAt(pos)!=ch) return false;
        pos++;
        return true;
    }

    private Object value(int depth) {
        check(depth<=12 && --remaining>=0);
        space();
        if (take('{')) {
            Map<String,Object> map=new HashMap<>();
            space();
            if (take('}')) return map;
            do {
                space();
                String key=string();
                space();
                check(take(':') && !map.containsKey(key));
                map.put(key,value(depth+1));
                space();
            } while (take(','));
            check(take('}'));
            return map;
        }
        if (take('[')) {
            List<Object> items=new ArrayList<>();
            space();
            if (take(']')) return items;
            do {
                items.add(value(depth+1));
                space();
            } while (take(','));
            check(take(']'));
            return items;
        }
        if (text.charAt(pos)=='"') return string();
        if (text.startsWith("true",pos)) { pos+=4; return Boolean.TRUE; }
        if (text.startsWith("false",pos)) { pos+=5; return Boolean.FALSE; }
        if (text.startsWith("null",pos)) { pos+=4; return null; }
        int start=pos;
        take('-');
        if (!take('0')) digits();
        boolean decimal=take('.');
        if (decimal) digits();
        if (take('e') || take('E')) {
            decimal=true;
            if (!take('+')) take('-');
            digits();
        }
        check(pos-start<=48);
        String token=text.substring(start,pos);
        if (!decimal) return Long.valueOf(token);
        double number=Double.parseDouble(token);
        check(Double.isFinite(number));
        return number;
    }

    private void digits() {
        int start=pos;
        while (pos<text.length() && text.charAt(pos)>='0' && text.charAt(pos)<='9') pos++;
        check(pos>start);
    }

    private String string() {
        check(take('"'));
        StringBuilder out=new StringBuilder();
        while (!take('"')) {
            char c=text.charAt(pos++);
            check(c>=32);
            if (c=='\\') {
                char esc=text.charAt(pos++);
                if (esc=='u') {
                    int code=0;
                    for (int i=0;i<4;i++) {
                        int digit=Character.digit(text.charAt(pos++),16);
                        check(digit>=0);
                        code=16*code+digit;
                    }
                    c=(char)code;
                } else {
                    int index="\"\\/bfnrt".indexOf(esc);
                    check(index>=0);
                    c="\"\\/\b\f\n\r\t".charAt(index);
                }
            }
            out.append(c);
        }
        return out.toString();
    }
}
