* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0634 vdd vin1 vin2 vout1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 n11 n13 vss vss ${nmos} ${width}
${prefix}3 n8 n5 vss vss ${nmos} ${width}
${prefix}4 n5 n5 vss vss ${nmos} ${width}
${prefix}5 n7 n6 vss vss ${nmos} ${width}
${prefix}6 vout1 n12 vss vss ${nmos} ${width}
${prefix}7 n12 n6 vss vss ${nmos} ${width}
${prefix}8 n11 vin2 n7 vss ${nmos} ${width}
${prefix}9 n8 vin1 n7 vss ${nmos} ${width}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n13 vin2 n10 n10 ${pmos} ${mir}
${prefix}12 n5 vin1 n10 n10 ${pmos} ${mir}
${prefix}13 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}14 vout1 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n8 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}20 n10 n9 vdd vdd ${pmos} ${mir}
R21 n9 n6 10k
.ends sky_at_0634
