* Analog Circuits SKY130, analogtobi_0848. See docs/source-audit.md.
.subckt gap_at_0848 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n7 vin1 n6 vss ${nmos} ${width}
${prefix}2 ib1 ib1 vss vss ${nmos} ${width}
${prefix}3 n6 ib1 vss vss ${nmos} ${width}
${prefix}4 vout1 vin2 n6 vss ${nmos} ${width}
${prefix}5 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
.ends gap_at_0848
