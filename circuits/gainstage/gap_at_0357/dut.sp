* Analog Circuits SKY130, analogtobi_0357. See docs/source-audit.md.
.subckt gap_at_0357 ib1 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb1 n12 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n13 vss ${nmos} ${width}
${prefix}3 n12 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n13 vin1 ib1 vss ${nmos} ${width}
${prefix}5 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}6 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 vb2 n11 n11 ${pmos} ${mir}
${prefix}8 vout1 vb2 n10 n10 ${pmos} ${mir}
.ends gap_at_0357
