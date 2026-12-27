* Analog Circuits SKY130, analogtobi_0638. See docs/source-audit.md.
.subckt gap_at_0638 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 n8 n9 vdd ${pmos} ${mir}
${prefix}4 n8 n8 n10 vdd ${pmos} ${mir}
${prefix}5 n7 n6 n13 vdd ${pmos} ${mir}
${prefix}6 n6 n6 n14 vdd ${pmos} ${mir}
${prefix}7 n13 n6 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n6 vdd vdd ${pmos} ${mir}
${prefix}9 n6 vin2 ib1 vss ${nmos} ${width}
${prefix}10 n8 vin1 ib1 vss ${nmos} ${width}
${prefix}11 n11 n7 vss vss ${nmos} ${width}
${prefix}12 n12 n7 vss vss ${nmos} ${width}
${prefix}13 vout1 n7 n11 vss ${nmos} ${width}
${prefix}14 n7 n7 n12 vss ${nmos} ${width}
R15 vout1 vss 10k
.ends gap_at_0638
