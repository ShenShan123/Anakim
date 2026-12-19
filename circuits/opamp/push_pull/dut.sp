* Complementary output stage driven by the mirrored pair.
.subckt push_pull ip im out bias vdd vss
${prefix}1 ref im src vss ${nmos} ${inp}
${prefix}2 first ip src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 first ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out first vdd vdd ${pmos} ${drive}
${prefix}7 out first vss vss ${nmos} ${sink}
Cc first out 'ccpf*1p'
.ends push_pull
