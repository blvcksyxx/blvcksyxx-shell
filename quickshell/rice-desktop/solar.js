.pragma library
// Where the planets are: the mean orbits of the Jet Propulsion Laboratory (E. M. Standish, good from 1800 to 2050), seen from the
// north of the solar system. Worked out here, nothing is asked online. tests/solar.py looks after it.
// a (AU), e, L (mean longitude), w (longitude of the perihelion), each with its change in a hundred years
var P = [
    ["Mercury", 0.38709927, 0.00000037, 0.20563593, 0.00001906, 252.25032350, 149472.67411175, 77.45779628, 0.16047689],
    ["Venus", 0.72333566, 0.00000390, 0.00677672, -0.00004107, 181.97909950, 58517.81538729, 131.60246718, 0.00268329],
    ["Earth", 1.00000261, 0.00000562, 0.01671123, -0.00004392, 100.46457166, 35999.37244981, 102.93768193, 0.32327364],
    ["Mars", 1.52371034, 0.00001847, 0.09339410, 0.00007882, -4.55343205, 19140.30268499, -23.94362959, 0.44441088],
    ["Jupiter", 5.20288700, -0.00011607, 0.04838624, -0.00013253, 34.39644051, 3034.74612775, 14.72847983, 0.21252668],
    ["Saturn", 9.53667594, -0.00125060, 0.05386179, -0.00050991, 49.95424423, 1222.49362201, 92.59887831, -0.41897216],
    ["Uranus", 19.18916464, -0.00196176, 0.04725744, -0.00004397, 313.23810451, 428.48202785, 170.95427630, 0.40805281],
    ["Neptune", 30.06992276, 0.00026291, 0.00859048, 0.00005105, -55.12002969, 218.45945325, 44.96476227, -0.32241464]
]
function norm(d) { d = d % 360; return d < 0 ? d + 360 : d }
function century(ms) { return (ms / 86400000 + 2440587.5 - 2451545.0) / 36525 }
// [longitude in degrees, distance from the Sun in AU] of planet i at a time (ms)
function at(i, ms) {
    var T = century(ms), p = P[i], R = Math.PI / 180
    var a = p[1] + p[2] * T, e = p[3] + p[4] * T, L = p[5] + p[6] * T, w = p[7] + p[8] * T
    var M = norm(L - w) * R, E = M
    for (var k = 0; k < 8; k++) E = E - (E - e * Math.sin(E) - M) / (1 - e * Math.cos(E))
    var v = 2 * Math.atan2(Math.sqrt(1 + e) * Math.sin(E / 2), Math.sqrt(1 - e) * Math.cos(E / 2))
    return [norm(v / R + w), a * (1 - e * Math.cos(E))]
}
// the Moon around the Earth, in the same picture: full when it is on the side away from the Sun
function moon(ms) { return norm(at(2, ms)[0] + 180 + 297.8501921 + 445267.1114034 * century(ms)) }
