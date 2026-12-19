* Differential pair with matched degeneration resistors.
.subckt source_degenerated ip im out bias vdd vss
${prefix}1 ref ip s1 vss ${nmos} ${inp}
${prefix}2 out im s2 vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 out ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
Rs1 s1 src 5k
Rs2 s2 src 5k
.ends source_degenerated
