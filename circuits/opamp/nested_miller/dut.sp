* Noninverting current-mirror middle stage and two Miller loops.
.subckt nested_miller ip im out bias vdd vss
${prefix}1 ref im src vss ${nmos} ${inp}
${prefix}2 first ip src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 first ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 sense first vss vss ${nmos} ${sink}
${prefix}7 sense sense vdd vdd ${pmos} ${drive}
${prefix}8 second sense vdd vdd ${pmos} ${drive}
${prefix}9 second bias vss vss ${nmos} ${sink}
${prefix}10 out second vdd vdd ${pmos} ${drive} M=2
${prefix}11 out bias vss vss ${nmos} ${sink} M=2
Couter first out 'ccpf*1p'
Cinner second out 'ccpf*0.3p'
.ends nested_miller
