package com.liskovsoft.smartyoutubetv2.common.utils;

import android.view.MotionEvent;

/**
 * Phone/tablet touch scrolling for the TV grids.
 * In portrait a video grid is wider than the screen, so it can move both ways. This makes one swipe move it
 * in one direction only, and stops sideways scrolling at the first and last column.
 * Does nothing without touch, so TVs behave as before. UI thread only.
 */
public final class TouchScroll {
    public static final int NONE = 0;
    public static final int VERTICAL = 1;
    public static final int HORIZONTAL = 2;
    /** Finger travel (px) before the direction is decided. Must stay below Android's own drag threshold. */
    private static final float DECIDE_PX = 6f;
    /** A thumb swipes in an arc, so sideways must clearly win. */
    private static final float SIDEWAYS_BIAS = 1.5f;

    private static Object sGrid;
    private static int sDirection;
    private static float sDownX;
    private static float sDownY;

    private TouchScroll() {
    }

    /** Before the grid handles a touch event. */
    public static void before(Object grid, MotionEvent e) {
        track(grid, e.getActionMasked(), e.getX(), e.getY());
    }

    /** After the grid handled it (a fling, if any, has started by now). */
    public static void after(Object grid, int action) {
        if ((action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) && sGrid == grid) {
            sGrid = null;
            sDirection = NONE;
        }
    }

    static void track(Object grid, int action, float x, float y) {
        if (action == MotionEvent.ACTION_DOWN) {
            sGrid = grid;
            sDirection = NONE;
            sDownX = x;
            sDownY = y;
        } else if (action == MotionEvent.ACTION_MOVE && sGrid == grid && sDirection == NONE) {
            float dx = Math.abs(x - sDownX);
            float dy = Math.abs(y - sDownY);
            if (Math.max(dx, dy) >= DECIDE_PX) {
                sDirection = dx > dy * SIDEWAYS_BIAS ? HORIZONTAL : VERTICAL;
            }
        }
    }

    /**
     * True while the current swipe goes the other way, on a grid that can move both ways.
     * One-direction lists are never blocked, or a slanted swipe would do nothing there.
     * @param orientation the grid's own: 0 = horizontal, 1 = vertical
     */
    public static boolean isBlocked(Object grid, int direction, int orientation, int numRows, boolean portrait) {
        return sDirection != NONE && sDirection != direction && sGrid == grid
                && numRows > 1 && (portrait || orientation == 0);
    }

    /** Limits a scroll step to what's left in that direction; never turns it around. */
    public static int clamp(int delta, int min, int max) {
        return delta > 0 ? Math.min(delta, Math.max(0, max)) : Math.max(delta, Math.min(0, min));
    }
}
