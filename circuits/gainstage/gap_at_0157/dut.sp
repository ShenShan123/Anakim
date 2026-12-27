* Analog Circuits SKY130, analogtobi_0157. See docs/source-audit.md.
.subckt gap_at_0157 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vb1 vss vss ${nmos} ${width}
${prefix}2 vout1 vin2 n7 vss ${nmos} ${width}
${prefix}3 n6 vin1 n7 vss ${nmos} ${width}
${prefix}4 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n6 vdd vdd ${pmos} ${mir}
.ends gap_at_0157
