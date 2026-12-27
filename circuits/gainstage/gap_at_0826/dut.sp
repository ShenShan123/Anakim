* Analog Circuits SKY130, analogtobi_0826. See docs/source-audit.md.
.subckt gap_at_0826 ib1 vb1 vb2 vb3 vb4 vdd vin1 vout1 vss
R1 vdd vout1 10k
${prefix}2 n10 vin1 vss vss ${nmos} ${width}
${prefix}3 vout1 n9 n10 vss ${nmos} ${width}
${prefix}4 n13 n10 ib1 vss ${nmos} ${width}
${prefix}5 n11 vb4 ib1 vss ${nmos} ${width}
${prefix}6 n9 vb2 n15 vss ${nmos} ${width}
${prefix}7 n12 vb2 n14 vss ${nmos} ${width}
${prefix}8 n15 n12 vss vss ${nmos} ${width}
${prefix}9 n14 n12 vss vss ${nmos} ${width}
${prefix}10 n11 vb3 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb1 n13 vdd ${pmos} ${mir}
${prefix}13 n12 vb1 n11 vdd ${pmos} ${mir}
.ends gap_at_0826
