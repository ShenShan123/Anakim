* Analog Circuits SKY130, analogtobi_0086. See docs/source-audit.md.
.subckt gap_at_0086 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 n8 vss ${nmos} ${width}
${prefix}2 vout1 vin1 n8 vss ${nmos} ${width}
${prefix}3 n8 vb1 vss vss ${nmos} ${width}
${prefix}4 vout2 n7 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 n7 vdd vdd ${pmos} ${mir}
R6 vout2 n7 10k
R7 n7 vout1 10k
.ends gap_at_0086
