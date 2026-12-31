package com.prismraw.camera;

import org.json.*;

/** Versioned non-destructive intent, not a rendering algorithm. */
final class EditRecipe {
    static final int VERSION=7;
    static final String RENDERER="prism-raw-0.3-v1";
    static final String WORKING_SPACE="linear-prophoto-d50-xy-v1";
    double exposureEv=0,temperatureK=5500,tint=0,contrast=0,highlights=0,shadows=0,saturation=0;
    final ToneCurve[] curves={new ToneCurve(),new ToneCurve(),new ToneCurve(),new ToneCurve()};
    int curveMask(){int mask=0;for(int i=0;i<(mode==2?1:4);i++)if(curves[i].active())mask|=1<<i;return mask;}
    double[] curveData(){
        double[] values=new double[97];values[96]=curveMask();
        for(int i=0;i<4;i++){float[] c=curves[i].coefficients();for(int j=0;j<24;j++)values[24*i+j]=c[j];}
        return values;
    }
    // Only set for a direct capture. Never serialized into an editor recipe.
    ColorCalibration captureCalibration;
    double jpegBoostEv;
    boolean asShotWhiteBalance=true;
    int decoder=RawDecoder.AMAZE;int mode=0;double filmStrength=1;
    int filmStock=0;double grain=0.35,halation=0.5;boolean scanFilm=false;
    static final String SPECTRAL="spektrafilm-e70771cf-prism-v1";
    JSONObject toJson(String sourceUri)throws JSONException{
        JSONObject j=new JSONObject();j.put("schemaVersion",VERSION);j.put("rawDecoder",RawDecoder.IDS[decoder]);JSONArray zones=new JSONArray();for(ToneCurve c:curves)zones.put(c.json());j.put("toneCurvesEv",zones);j.put("sourceUri",sourceUri);
        j.put("workingSpace",WORKING_SPACE);j.put("whiteBalanceMode",asShotWhiteBalance?"asShot":"temperatureTint");
        j.put("exposureEv",exposureEv);j.put("temperatureK",temperatureK);j.put("tint",tint);j.put("contrast",contrast);
        j.put("highlights",highlights);j.put("shadows",shadows);j.put("saturation",saturation);
        j.put("output",new JSONObject().put("format","JPEG").put("colorSpace","sRGB").put("embedICC",true).put("quality",95));
        j.put("rendererVersion",mode==3?SPECTRAL:RENDERER);j.put("filmStock",filmStock);j.put("grain",grain);j.put("halation",halation);j.put("scanFilm",scanFilm);j.put("mode",mode);j.put("filmStrength",filmStrength);j.put("filmModel",FilmEngine.MODEL);return j;
    }
    static EditRecipe fromJson(JSONObject j,String expectedUri)throws JSONException{
        int version=j.getInt("schemaVersion");
        if((version!=1&&version!=2&&version!=3&&version!=4&&version!=5&&version!=6&&version!=VERSION)||!j.getString("sourceUri").equals(expectedUri)||!j.getString("workingSpace").equals(WORKING_SPACE))throw new JSONException("不兼容的编辑配方");
        if(!j.has("rendererVersion")||(version==1?!j.isNull("rendererVersion"):!(RENDERER.equals(j.getString("rendererVersion"))||(version>=3&&SPECTRAL.equals(j.getString("rendererVersion"))))))throw new JSONException("本版无法解释已有显影版本");
        JSONObject output=j.getJSONObject("output");
        if(!output.getString("format").equals("JPEG")||!output.getString("colorSpace").equals("sRGB")||!output.getBoolean("embedICC")||output.getInt("quality")!=95)throw new JSONException("不兼容的导出设置");
        EditRecipe r=new EditRecipe();r.decoder=version<5?RawDecoder.AMAZE:RawDecoder.parse(j.getString("rawDecoder"),version);if(version>=4){JSONArray zones=j.getJSONArray("toneCurvesEv");if(zones.length()!=4)throw new JSONException("曲线通道数量错误");for(int i=0;i<4;i++)r.curves[i].read(zones.getJSONArray(i));}if(version>=2){r.mode=j.getInt("mode");if(r.mode<0||r.mode>(version>=3?3:2)||!FilmEngine.MODEL.equals(j.getString("filmModel")))throw new JSONException("不兼容的模型或模式");r.filmStrength=bounded(j,"filmStrength",0,1);}if(version>=3){r.filmStock=j.getInt("filmStock");if(r.filmStock<0||r.filmStock>3)throw new JSONException("未知胶片");r.grain=bounded(j,"grain",0,2);r.halation=bounded(j,"halation",0,2);r.scanFilm=j.getBoolean("scanFilm");if(!j.getString("rendererVersion").equals(r.mode==3?SPECTRAL:RENDERER))throw new JSONException("显影器与模式不匹配");}String wb=j.getString("whiteBalanceMode");
        if(!wb.equals("asShot")&&!wb.equals("temperatureTint"))throw new JSONException("未知白平衡模式");r.asShotWhiteBalance=wb.equals("asShot");
        r.exposureEv=bounded(j,"exposureEv",-5,5);r.temperatureK=bounded(j,"temperatureK",2000,12000);r.tint=bounded(j,"tint",-100,100);
        r.contrast=bounded(j,"contrast",-100,100);r.highlights=bounded(j,"highlights",-100,100);r.shadows=bounded(j,"shadows",-100,100);r.saturation=bounded(j,"saturation",-100,100);return r;
    }
    private static double bounded(JSONObject j,String key,double lo,double hi)throws JSONException{double v=j.getDouble(key);if(!Double.isFinite(v)||v<lo||v>hi)throw new JSONException("配方参数超出范围："+key);return v;}
}
