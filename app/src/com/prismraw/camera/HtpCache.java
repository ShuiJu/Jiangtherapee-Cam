package com.prismraw.camera;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.file.*;
import java.security.*;
import java.util.Locale;

/** Only this tree belongs to the context cache. Never follow directory links. */
final class HtpCache {
    static final String QNN="2.52.0";
    final File root,platform,version;
    private final String soc;
    HtpCache(File home,String soc,String hardware,String board) {
        root=new File(home,"htp");
        this.soc=soc;
        // Stub libraries describe supported architectures, not the active DSP.
        // Separate even distinct SoCs that have the same DSP revision.
        String key=(soc+"_"+hardware+"_"+board).toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9_.-]","_");
        platform=new File(root,"soc-"+key);
        version=new File(platform,"qnn-"+QNN);
    }
    File model(String token) { return new File(version,token); }
    static String token(String prefix,ByteBuffer model) throws GeneralSecurityException {
        MessageDigest hash=MessageDigest.getInstance("SHA-256");
        hash.update(model.duplicate());
        StringBuilder name=new StringBuilder(prefix);
        for(byte b:hash.digest()) name.append(Character.forDigit(b>>4&15,16)).append(Character.forDigit(b&15,16));
        return name.toString();
    }
    boolean cached(String prefix) {
        File[] models=version.listFiles((d,n)->n.startsWith(prefix));
        if(models!=null) for(File model:models) if(FirstRunState.hasContext(model)) return true;
        return false;
    }
    // Only migrate a positively identified current-platform 2.52 context.
    // Old fingerprint-only names cannot prove that another platform owns them.
    File migrate(File old,String token) {
        File dest=model(token);
        if(!dest.exists() && FirstRunState.hasContext(old)) {
            String[] meta=old.list((d,n)->n.startsWith(token+QNN+"_") && n.endsWith(".bin"));
            if(meta!=null && meta.length>0 && (version.isDirectory() || version.mkdirs())) old.renameTo(dest);
        }
        return dest;
    }
    boolean legacySeeds(File codeCache,boolean delete) throws IOException {
        // The two retired 2.41 asset directories shipped exclusively for SM8850.
        if(soc.isEmpty() || soc.equalsIgnoreCase("unknown") || soc.toUpperCase(Locale.ROOT).contains("SM8850")) return false;
        for(String name:new String[]{"nezha112-prior","n7v5-nezha-312-241-frame-f258c11f33a3"}) {
            File dir=new File(codeCache,name);
            if(delete) remove(dir);
            else if(populated(dir)) return true;
        }
        return false;
    }
    static void remove(File file) throws IOException {
        Path path=file.toPath();
        if(Files.isDirectory(path,LinkOption.NOFOLLOW_LINKS)) {
            try(DirectoryStream<Path> children=Files.newDirectoryStream(path)) {
                for(Path child:children) remove(child.toFile());
            }
        }
        Files.deleteIfExists(path);
    }
    private static boolean populated(File dir) {
        if(!Files.isDirectory(dir.toPath(),LinkOption.NOFOLLOW_LINKS)) return false;
        File[] files=dir.listFiles();
        if(files!=null) for(File f:files) {
            if(Files.isRegularFile(f.toPath(),LinkOption.NOFOLLOW_LINKS) && f.getName().endsWith(".bin") || populated(f)) return true;
        }
        return false;
    }
    boolean foreign(boolean delete) throws IOException {
        File[] dirs=root.listFiles((d,n)->n.startsWith("soc-") && !n.equals(platform.getName()));
        if(dirs!=null) for(File dir:dirs) {
            if(delete) remove(dir);
            else if(populated(dir)) return true;
        }
        return false;
    }
    interface Open<T> { T open() throws Exception; }
    static <T> T recover(File cache,Open<T> attempt) throws Exception {
        if(cache.exists() && !FirstRunState.hasContext(cache)) remove(cache);
        try {return attempt.open();}
        catch(Exception|LinkageError failed) {
            if(failed instanceof InterruptedException || Thread.currentThread().isInterrupted()) throw failed;
            // Close the rejected interpreter/delegate in attempt before deleting:
            // QNN can write a context at teardown. Retry the same mapped model once.
            remove(cache);
            try {return attempt.open();}
            catch(Exception|LinkageError retry) {retry.addSuppressed(failed);throw retry;}
        }
    }
}
