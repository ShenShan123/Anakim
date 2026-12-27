* Analog Circuits SKY130, analogtobi_1034. See docs/source-audit.md.
.subckt gap_at_1034 ib1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout2 vdd vdd ${pmos} ${mir}
${prefix}3 vout2 vout1 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 ib1 vss vss ${nmos} ${width}
${prefix}6 n7 ib1 vss vss ${nmos} ${width}
${prefix}7 vout2 vin2 n7 vss ${nmos} ${width}
${prefix}8 vout1 vin1 n7 vss ${nmos} ${width}
.ends gap_at_1034
