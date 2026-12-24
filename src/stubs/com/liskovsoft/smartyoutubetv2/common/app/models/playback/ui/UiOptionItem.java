package com.liskovsoft.smartyoutubetv2.common.app.models.playback.ui;
public class UiOptionItem implements OptionItem {
    public boolean isSelected() { return false; }
    public static OptionItem from(CharSequence t, OptionCallback c) { return null; }
    public static OptionItem from(CharSequence t, OptionCallback c, boolean checked) { return null; }
}
