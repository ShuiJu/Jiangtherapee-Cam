package com.prismraw.camera;

public final class FlashRescanStateTest {
    public static void main(String[] args) {
        assert !FlashSetup.rescanVisible(false,true,true,false);
        assert !FlashSetup.rescanVisible(true,false,true,false);
        assert !FlashSetup.rescanVisible(true,true,false,false);
        assert !FlashSetup.rescanVisible(true,true,true,true);
        assert FlashSetup.rescanVisible(true,true,true,false);
        System.out.println("FlashRescanStateTest passed");
    }
}
