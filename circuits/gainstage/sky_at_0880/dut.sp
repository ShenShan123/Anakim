* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0880 ib1 ib2 ib3 ib4 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vin2 vb1 vdd vdd ${pmos} ${mir}
${prefix}2 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}3 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 n13 vdd vdd ${pmos} ${mir}
${prefix}6 vss ib1 n13 vdd ${pmos} ${mir}
${prefix}7 vss ib1 n15 vdd ${pmos} ${mir}
${prefix}8 n12 vout1 ib3 vdd ${pmos} ${mir}
${prefix}9 n14 vin2 ib3 vdd ${pmos} ${mir}
${prefix}10 vss n11 vout1 vdd ${pmos} ${mir}
${prefix}11 n11 n11 vin2 vdd ${pmos} ${mir}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vin2 vin1 vss vss ${nmos} ${width}
${prefix}14 n13 vout1 ib2 vss ${nmos} ${width}
${prefix}15 n15 vin2 ib2 vss ${nmos} ${width}
${prefix}16 vdd ib4 n14 vss ${nmos} ${width}
${prefix}17 vdd ib4 n12 vss ${nmos} ${width}
${prefix}18 ib4 n12 vss vss ${nmos} ${width}
${prefix}19 vout1 n14 vss vss ${nmos} ${width}
${prefix}20 n14 n12 vss vss ${nmos} ${width}
${prefix}21 n12 n12 vss vss ${nmos} ${width}
${prefix}22 n11 vin1 vss vss ${nmos} ${width}
${prefix}23 vdd n10 vout1 vss ${nmos} ${width}
${prefix}24 n10 n10 vin2 vss ${nmos} ${width}
C25 n15 vout1 1p
C26 vout1 n14 1p
.ends sky_at_0880
