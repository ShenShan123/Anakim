* Analog Circuits SKY130, analogtobi_0215. See docs/source-audit.md.
.subckt gap_at_0215 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}2 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}3 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}6 vout2 vout2 vdd vdd ${pmos} ${mir}
.ends gap_at_0215
