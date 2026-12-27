* Analog Circuits SKY130, analogtobi_0912. See docs/source-audit.md.
.subckt gap_at_0912 ib1 ib2 vdd vin1 vin2 vout1 vss
${prefix}1 ib2 ib2 n13 vdd ${pmos} ${mir}
${prefix}2 vss ib2 n12 vdd ${pmos} ${mir}
${prefix}3 n8 ib1 n11 vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n10 n16 vdd ${pmos} ${mir}
${prefix}6 n10 n10 n9 vdd ${pmos} ${mir}
${prefix}7 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n7 vss vss ${nmos} ${width}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 vout1 n8 n15 vss ${nmos} ${width}
${prefix}12 n8 n8 n7 vss ${nmos} ${width}
${prefix}13 vdd vin2 n13 vss ${nmos} ${width}
${prefix}14 vdd vin2 n11 vss ${nmos} ${width}
${prefix}15 n10 vin1 n12 vss ${nmos} ${width}
${prefix}16 vdd vin1 n14 vss ${nmos} ${width}
.ends gap_at_0912
