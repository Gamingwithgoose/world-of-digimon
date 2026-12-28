"""Shared Wrath MD20 timing rules for TS and pack models."""
import numpy as np


def flags(action):
    # Embedded tracks. Stand and locomotion repeat, death holds the last
    # sample, other actions finish. Match the client's Raptor sequences.
    return 0x20 if action in (0, 4, 5) else 0x23 if action == 1 else 0x21


def cyclic_pose(a):
    """Blend across the boundary in pose space, with matching seam tangents."""
    a = a.copy()
    if len(a) < 4:
        a[-1] = a[0]
        return a
    # Align adjacent quaternions before blending. Preserve full turns by
    # keeping the equivalent +/- end representations on their own sides.
    q = a[..., 3:7]
    q[1:] *= np.cumprod(np.where((q[:-1]*q[1:]).sum(-1, keepdims=True)<0, -1., 1.), axis=0)
    sign = np.where((q[0]*q[-1]).sum(-1, keepdims=True)<0, -1., 1.)
    n = min(12, max(1, (len(a)-1)//4))
    left = a[-n-1:].copy()
    right = a[:n+1].copy()
    left[..., 3:7] *= sign
    middle = .5*(left[-1]+right[0])
    # Carry half the endpoint difference into each side with a cosine
    # taper. The samples away from the seam remain exactly as authored.
    taper = (.5+.5*np.cos(np.linspace(0, np.pi, n+1)))[:,None,None]
    left += taper[::-1]*(middle-left[-1])
    right += taper*(middle-right[0])
    if n >= 2:
        center = .5*middle + .25*(left[-2]+right[1])
        tangent = .5*(right[1]-left[-2])
        left[-2], right[1] = center-tangent, center+tangent
        left[-1] = right[0] = center
    left[..., 3:7] *= sign
    a[-n-1:], a[:n+1] = left, right
    q /= np.maximum(1.e-12, np.linalg.norm(q, axis=-1, keepdims=True))
    a[..., 7:] = np.maximum(1.e-4, a[..., 7:])
    return a
