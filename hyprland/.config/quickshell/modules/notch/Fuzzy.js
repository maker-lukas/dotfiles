.pragma library

function score(needle, hay) {
    needle = needle.toLowerCase()
    hay = hay.toLowerCase()
    if (!needle) return 0

    let ni = 0, s = 0, last = -2
    for (let hi = 0; hi < hay.length && ni < needle.length; hi++) {
        if (hay[hi] !== needle[ni]) continue
        s += 1
        if (hi === last + 1) s += 2
        if (hi === 0 || " -_.".includes(hay[hi - 1])) s += 3
        last = hi
        ni++
    }
    return ni === needle.length ? s - hay.length * 0.05 : -1
}