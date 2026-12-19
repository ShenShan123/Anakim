* PMOS differential pair folded through NMOS common gates.
.subckt folded_cascode ip im out bias vdd vss
Ebp bp vss vol='v(vdd)-v(bias)'
Ebn bn vss vol='0.64*v(vdd)'
${prefix}1 left ip src vdd ${pmos} ${inp}
${prefix}2 right im src vdd ${pmos} ${inp}
${prefix}3 left bias vss vss ${nmos} ${tail}
${prefix}4 right bias vss vss ${nmos} ${tail}
${prefix}5 src bp vdd vdd ${pmos} ${tail}
${prefix}6 ref bn left vss ${nmos} ${inp}
${prefix}7 out bn right vss ${nmos} ${inp}
${prefix}8 ref ref vdd vdd ${pmos} ${mir}
${prefix}9 out ref vdd vdd ${pmos} ${mir}
.ends folded_cascode
