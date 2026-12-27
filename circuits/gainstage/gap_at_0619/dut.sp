* Analog Circuits SKY130, analogtobi_0619. See docs/source-audit.md.
.subckt gap_at_0619 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n6 vin1 ib1 vss ${nmos} ${width}
${prefix}2 n7 vin2 ib1 vss ${nmos} ${width}
${prefix}3 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}5 n6 n6 vdd vdd ${pmos} ${mir}
R6 vout1 vss 10k
.ends gap_at_0619
