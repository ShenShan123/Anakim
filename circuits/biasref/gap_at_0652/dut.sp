* Analog Circuits SKY130, analogtobi_0652. See docs/source-audit.md.
.subckt gap_at_0652 ib1 vb1 vdd vout1 vss
${prefix}1 n7 ib1 vss vss ${nmos} ${width}
${prefix}2 n10 ib1 vss vss ${nmos} ${width}
${prefix}3 ib1 ib1 vss vss ${nmos} ${width}
${prefix}4 n6 n8 n10 vss ${nmos} ${width}
${prefix}5 n5 vb1 n10 vss ${nmos} ${width}
${prefix}6 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}9 n6 n5 vdd vdd ${pmos} ${mir}
R10 n9 vss 10k
R11 n8 vss 10k
R12 vout1 n8 10k
C13 n6 n7 1p
C14 vout1 n9 1p
.ends gap_at_0652
