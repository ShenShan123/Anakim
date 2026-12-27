* Analog Circuits SKY130, analogtobi_1031. See docs/source-audit.md.
.subckt gap_at_1031 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 n15 vdd ${pmos} ${mir}
${prefix}2 n11 n10 n14 vdd ${pmos} ${mir}
${prefix}3 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}5 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n7 vdd vdd ${pmos} ${mir}
R8 n9 n8 10k
R9 n11 n10 10k
${prefix}10 n6 vb1 vss vss ${nmos} ${width}
${prefix}11 n10 vb1 vss vss ${nmos} ${width}
${prefix}12 n13 n8 vss vss ${nmos} ${width}
${prefix}13 n12 n8 vss vss ${nmos} ${width}
${prefix}14 vout1 n9 n13 vss ${nmos} ${width}
${prefix}15 n8 n9 n12 vss ${nmos} ${width}
${prefix}16 n7 vin1 n6 vss ${nmos} ${width}
${prefix}17 n16 vin2 n6 vss ${nmos} ${width}
C18 vout1 vss 1p
.ends gap_at_1031
