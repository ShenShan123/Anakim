* Analog Circuits SKY130, analogtobi_0356. See docs/source-audit.md.
.subckt port_at_0356 ib100 ib101 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb1 n12 vss ${nmos} ${width}
${prefix}2 vout1 vb1 n14 vss ${nmos} ${width}
${prefix}3 n12 vin2 n10 vss ${nmos} ${width}
${prefix}4 n14 vin1 n10 vss ${nmos} ${width}
${prefix}5 n10 ib100 vss vss ${nmos} ${width}
${prefix}6 ib100 ib100 vss vss ${nmos} ${width}
${prefix}7 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}9 vout2 vb2 n13 vdd ${pmos} ${mir}
${prefix}10 vout1 vb2 n15 vdd ${pmos} ${mir}
${prefix}11 ib101 n11 vdd vdd ${pmos} ${mir}
.ends port_at_0356
