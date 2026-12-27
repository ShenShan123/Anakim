* Analog Circuits SKY130, analogtobi_0088. See docs/source-audit.md.
.subckt gap_at_0088 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 n7 vss ${nmos} ${width}
${prefix}2 vout1 vin1 n7 vss ${nmos} ${width}
${prefix}3 n7 vb1 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 vb1 vdd vdd ${pmos} ${mir}
.ends gap_at_0088
