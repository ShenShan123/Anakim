* Analog Circuits SKY130, analogtobi_0687. See docs/source-audit.md.
.subckt gap_at_0687 ib1 ib2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}2 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 vout2 ib1 vdd vdd ${pmos} ${mir}
${prefix}6 vout2 vin2 ib2 vss ${nmos} ${width}
${prefix}7 vout1 vin1 ib2 vss ${nmos} ${width}
.ends gap_at_0687
