* Analog Circuits SKY130, analogtobi_0353. See docs/source-audit.md.
.subckt gap_at_0353 ib1 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n8 vin1 ib1 vss ${nmos} ${width}
${prefix}2 n9 vin2 ib1 vss ${nmos} ${width}
${prefix}3 vout2 vb1 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vss vss ${nmos} ${width}
${prefix}5 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 n9 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 n8 vdd vdd ${pmos} ${mir}
.ends gap_at_0353
