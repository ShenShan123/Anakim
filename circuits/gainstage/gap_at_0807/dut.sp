* Analog Circuits SKY130, analogtobi_0807. See docs/source-audit.md.
.subckt gap_at_0807 ib1 vb1 vb2 vb3 vdd vin1 vout1 vss
${prefix}1 vdd n13 vout1 vss ${nmos} ${width}
${prefix}2 n9 vout1 ib1 vss ${nmos} ${width}
${prefix}3 n10 vin1 ib1 vss ${nmos} ${width}
${prefix}4 n13 vb2 n11 vss ${nmos} ${width}
${prefix}5 n8 vb2 n12 vss ${nmos} ${width}
${prefix}6 n11 n8 vss vss ${nmos} ${width}
${prefix}7 n12 n8 vss vss ${nmos} ${width}
C8 vout1 vss 1p
C9 vout1 n13 1p
${prefix}10 n9 vb3 vdd vdd ${pmos} ${mir}
${prefix}11 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n13 vb1 n9 vdd ${pmos} ${mir}
${prefix}13 n8 vb1 n10 vdd ${pmos} ${mir}
.ends gap_at_0807
