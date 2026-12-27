* Analog Circuits SKY130, analogtobi_0041. See docs/source-audit.md.
.subckt gap_at_0041 ib1 vb1 vb2 vb3 vdd vin1 vout1 vss
${prefix}1 ib1 vin1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vb2 n8 vdd ${pmos} ${mir}
${prefix}3 n8 vb3 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 ib1 vss ${nmos} ${width}
.ends gap_at_0041
