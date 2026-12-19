* Symmetric current-mirror OTA. Left branch sources and right branch sinks output current.
.subckt symmetric_mirror ip im out bias vdd vss
${prefix}1 ref ip src vss ${nmos} ${inp}
${prefix}2 right im src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 right right vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out ref vdd vdd ${pmos} ${mir}
${prefix}7 copy right vdd vdd ${pmos} ${mir}
${prefix}8 copy copy vss vss ${nmos} ${inp}
${prefix}9 out copy vss vss ${nmos} ${inp}
.ends symmetric_mirror
