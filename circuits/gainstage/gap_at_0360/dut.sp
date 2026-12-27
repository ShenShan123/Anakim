* Analog Circuits SKY130, analogtobi_0360. See docs/source-audit.md.
.subckt gap_at_0360 ib1 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n10 n10 n14 vss ${nmos} ${width}
${prefix}2 n14 n10 ib1 vss ${nmos} ${width}
${prefix}3 vout2 n10 n12 vss ${nmos} ${width}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n13 vin1 ib1 vss ${nmos} ${width}
${prefix}6 n12 vin2 ib1 vss ${nmos} ${width}
R7 n10 vdd 10k
${prefix}8 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}9 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}10 vout2 vb2 n11 n11 ${pmos} ${mir}
${prefix}11 vout1 vb2 n9 n9 ${pmos} ${mir}
.ends gap_at_0360
