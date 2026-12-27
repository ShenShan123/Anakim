* Analog Circuits SKY130, analogtobi_0823. See docs/source-audit.md.
.subckt gap_at_0823 vdd vin1 vout1 vss
${prefix}1 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}2 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n6 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n5 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n8 vss vss ${nmos} ${width}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n4 n8 vss vss ${nmos} ${width}
${prefix}8 n8 n8 vss vss ${nmos} ${width}
${prefix}9 n6 vss n4 vss ${nmos} ${width}
${prefix}10 n5 vin1 n4 vss ${nmos} ${width}
R11 vdd n8 10k
.ends gap_at_0823
