* Analog Circuits SKY130, analogtobi_0675. See docs/source-audit.md.
.subckt gap_at_0675 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n6 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}3 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n6 vdd vdd ${pmos} ${mir}
.ends gap_at_0675
