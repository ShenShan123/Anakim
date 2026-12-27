* Analog Circuits SKY130, analogtobi_0075. See docs/source-audit.md.
.subckt gap_at_0075 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 n7 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}4 vout1 vin1 ib1 vss ${nmos} ${width}
R5 vout1 n7 10k
R6 n7 vout2 10k
.ends gap_at_0075
