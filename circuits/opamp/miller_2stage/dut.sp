* Two-stage Miller amplifier. The second common-source stage inverts.
.subckt miller_2stage ip im out bias vdd vss
${prefix}1 ref im src vss ${nmos} ${inp}
${prefix}2 first ip src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 first ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out first vdd vdd ${pmos} ${drive}
${prefix}7 out bias vss vss ${nmos} ${sink}
Cc first out 'ccpf*1p'
.ends miller_2stage
