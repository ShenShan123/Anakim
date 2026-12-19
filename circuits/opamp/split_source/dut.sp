* Miller amplifier with local source degeneration of the input pair.
.subckt split_source ip im out bias vdd vss
${prefix}1 ref im s1 vss ${nmos} ${inp}
${prefix}2 first ip s2 vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 first ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out first vdd vdd ${pmos} ${drive}
${prefix}7 out bias vss vss ${nmos} ${sink}
Rs1 s1 src 2k
Rs2 s2 src 2k
Cc first out 'ccpf*1p'
.ends split_source
