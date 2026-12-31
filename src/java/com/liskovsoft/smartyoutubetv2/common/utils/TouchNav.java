package com.liskovsoft.smartyoutubetv2.common.utils;

import android.os.Handler;
import android.os.Looper;


/**
 * Touch-screen fix for the side menu (phones, tablets, BlueStacks).
 *
 * (Hooked via BrowseActivity.dispatchTouchEvent, not a Window.Callback wrapper: SmartTube's bundled Chromium
 * crashes the app if an activity's window callback is replaced.)
 *
 * SmartTube is built for TV remotes: the side menu closes when focus moves right, which never happens with a
 * finger. On touch screens:
 *  - touching the videos to the right of the open menu closes it,
 *  - swiping left on the open menu closes it,
 *  - tapping a menu item opens that section and then closes the menu.
 * Back (button or the system edge gesture) opens the menu, as before. Animations start only after the finger
 * lifts and never while another one runs, so they can't fight a scroll.
 * Remote/D-pad input never produces touch events, so TV behaviour is unchanged.
 *
 * Pure reflection: no stubs needed.
 */
public final class TouchNav {
    private TouchNav() {
    }

    static volatile boolean sFingerDown;
    private static final Handler MAIN = new Handler(Looper.getMainLooper());

    private static volatile java.lang.ref.WeakReference<Object> sFragment;
    private static final Wrap STATE = new Wrap(null, null);

    /** Called from BrowseFragment.onResume(): remembers the fragment whose side menu we control. */
    public static void attach(Object fragment) {
        sFragment = new java.lang.ref.WeakReference<Object>(fragment);
    }

    /** Called from BrowseActivity.dispatchTouchEvent() before the event is delivered. Never throws. */
    public static void onTouch(Object ev) {
        try {
            java.lang.ref.WeakReference<Object> r = sFragment;
            Object f = r == null ? null : r.get();
            if (f == null || ev == null) return;
            if (!(Boolean) f.getClass().getMethod("isAdded").invoke(f)) return;
            STATE.fragment = f;
            STATE.onTouch(ev);
        } catch (Throwable ignored) {
        }
    }

    static Object call(Object o, String name) throws Exception {
        return o.getClass().getMethod(name).invoke(o);
    }

    static final class Wrap {
        final Object target;
        volatile Object fragment;
        float downX = -1, downY;
        boolean downInMenu, downInContent;

        Wrap(Object target, Object fragment) {
            this.target = target;
            this.fragment = fragment;
        }

        void onTouch(Object ev) throws Exception {
            Class<?> c = ev.getClass();
            int action = (Integer) c.getMethod("getActionMasked").invoke(ev);
            float x = (Float) c.getMethod("getRawX").invoke(ev);
            float y = (Float) c.getMethod("getRawY").invoke(ev);
            final Object f = fragment;
            if (f == null) return;
            float density = density(f);
            boolean showing = (Boolean) f.getClass().getMethod("isShowingHeaders").invoke(f);

            if (action == 0) {   // ACTION_DOWN
                downX = x;
                downY = y;
                sFingerDown = true;
                downInMenu = false;
                downInContent = false;
                if (showing) {
                    float right = menuRight(f);
                    if (right > 0 && x > right) downInContent = true;
                    else downInMenu = true;
                }
            } else if ((action == 1 || action == 3) && downX >= 0) {   // ACTION_UP / ACTION_CANCEL
                sFingerDown = false;
                float dx = x - downX, dy = Math.abs(y - downY);
                float swipe = 60 * density;
                float tap = 12 * density;
                // Animate only after the finger is up: starting the menu animation mid-drag left the grid stuck off screen.
                if (downInContent) transitionLater(f, false, 150);   // touched the videos: close the menu
                else if (action == 1 && downInMenu && dx < -swipe && dy < Math.abs(dx)) transitionLater(f, false, 0);   // swiped the menu away
                else if (action == 1 && downInMenu && Math.abs(dx) < tap && dy < tap) transitionLater(f, false, 400);   // picked a section
                downX = -1;
            } else if (action == 5) {   // ACTION_POINTER_DOWN: multi-touch, ignore this gesture
                downInContent = false;
                downInMenu = false;
            }
        }

        static float density(Object fragment) {
            try {
                Object res = call(fragment, "getResources");
                Object dm = call(res, "getDisplayMetrics");
                return dm.getClass().getField("density").getFloat(dm);
            } catch (Throwable t) {
                return 2f;
            }
        }

        static float menuRight(Object fragment) {
            try {
                Object headers = call(fragment, "getHeadersSupportFragment");
                Object v = headers == null ? null : call(headers, "getView");
                if (v == null) return -1;
                int[] loc = new int[2];
                v.getClass().getMethod("getLocationOnScreen", int[].class).invoke(v, (Object) loc);
                int w = (Integer) v.getClass().getMethod("getWidth").invoke(v);
                return w <= 0 ? -1 : loc[0] + w;
            } catch (Throwable t) {
                return -1;
            }
        }

        static void transition(Object f, boolean show) {
            transitionLater(f, show, 0);
        }

        static void transitionLater(final Object f, final boolean show, long delayMs) {
            MAIN.postDelayed(new Runnable() {
                @Override
                public void run() {
                    try {
                        if (sFingerDown) return;   // a new gesture started: never animate under the finger
                        if ((Boolean) f.getClass().getMethod("isInHeadersTransition").invoke(f)) return;
                        if (!(Boolean) f.getClass().getMethod("isResumed").invoke(f)) return;
                        boolean showing = (Boolean) f.getClass().getMethod("isShowingHeaders").invoke(f);
                        if (showing != show) f.getClass().getMethod("startHeadersTransition", boolean.class).invoke(f, show);
                    } catch (Throwable ignored) {
                    }
                }
            }, delayMs);
        }
    }
}
