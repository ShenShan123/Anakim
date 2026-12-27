* Analog Circuits SKY130, analogtobi_0846. See docs/source-audit.md.
.subckt gap_at_0846 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 ib1 ib1 vss vss ${nmos} ${width}
${prefix}2 n6 ib1 vss vss ${nmos} ${mir}
${prefix}3 vout1 vin2 n6 vss ${nmos} ${mir}
${prefix}4 n7 vin1 n6 vss ${nmos} ${mir}
R5 vdd vout1 10k
R6 vdd n7 10k
.ends gap_at_0846
