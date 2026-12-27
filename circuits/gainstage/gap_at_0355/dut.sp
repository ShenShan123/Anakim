* Analog Circuits SKY130, analogtobi_0355. See docs/source-audit.md.
.subckt gap_at_0355 ib1 ib2 vb1 vb2 vb3 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n12 vin2 ib2 vss ${nmos} ${width}
${prefix}2 n11 vin1 ib2 vss ${nmos} ${width}
${prefix}3 vout2 vb1 n15 vss ${nmos} ${width}
${prefix}4 vout1 vb1 n16 vss ${nmos} ${width}
${prefix}5 n15 vb3 vss vss ${nmos} ${width}
${prefix}6 n16 vb3 vss vss ${nmos} ${width}
${prefix}7 n14 vin2 ib1 vss ${nmos} ${width}
${prefix}8 n13 vin1 ib1 vss ${nmos} ${width}
R9 vdd n11 10k
R10 vdd n12 10k
${prefix}11 n14 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}13 vout2 vb2 n14 vdd ${pmos} ${mir}
${prefix}14 vout1 vb2 n13 vdd ${pmos} ${mir}
.ends gap_at_0355
