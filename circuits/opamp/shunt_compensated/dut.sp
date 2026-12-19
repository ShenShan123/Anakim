* Two-stage amplifier with a shunt capacitor at the first-stage output.
.subckt shunt_compensated ip im out bias vdd vss
${prefix}1 ref im src vss ${nmos} ${inp}
${prefix}2 first ip src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 first ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out first vdd vdd ${pmos} ${drive}
${prefix}7 out bias vss vss ${nmos} ${sink}
Cc first vss 'ccpf*1p'
.ends shunt_compensated
