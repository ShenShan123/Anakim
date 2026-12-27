* Analog Circuits SKY130, analogtobi_0305. See docs/source-audit.md.
.subckt port_at_0305 vb1 vb2 vb3 vb4 vcm1 vdd vout1 vout2 vss
${prefix}1 n11 vb4 vss vss ${nmos} ${width}
${prefix}2 n12 vb4 vss vss ${nmos} ${width}
${prefix}3 vout1 vb1 n11 vss ${nmos} ${width}
${prefix}4 vout2 vb1 n12 vss ${nmos} ${width}
R5 vcm1 vout2 10k
R6 vout1 vcm1 10k
${prefix}7 vout1 vb2 n9 vdd ${pmos} ${mir}
${prefix}8 vout2 vb2 n10 vdd ${pmos} ${mir}
${prefix}9 n9 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 n10 vb3 vdd vdd ${pmos} ${mir}
.ends port_at_0305
