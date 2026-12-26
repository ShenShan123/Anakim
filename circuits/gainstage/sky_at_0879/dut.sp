* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0879 ib1 ib2 ib3 ib4 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vss n10 vout1 vdd ${pmos} ${mir}
${prefix}2 n10 n10 vin2 vdd ${pmos} ${mir}
${prefix}3 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n11 vout1 ib3 vdd ${pmos} ${mir}
${prefix}6 n13 vin2 ib3 vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 ib1 n12 vdd vdd ${pmos} ${mir}
${prefix}9 vss ib1 n12 vdd ${pmos} ${mir}
${prefix}10 vss ib1 n14 vdd ${pmos} ${mir}
${prefix}11 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vin1 vss vss ${nmos} ${width}
${prefix}13 vdd n15 vout1 vss ${nmos} ${width}
${prefix}14 n15 n15 vin2 vss ${nmos} ${width}
${prefix}15 vout1 n13 vss vss ${nmos} ${width}
${prefix}16 ib4 n11 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vss vss ${nmos} ${width}
${prefix}19 vdd ib4 n13 vss ${nmos} ${width}
${prefix}20 vdd ib4 n11 vss ${nmos} ${width}
${prefix}21 n12 vout1 ib2 vss ${nmos} ${width}
${prefix}22 n14 vin2 ib2 vss ${nmos} ${width}
C23 vout1 n13 1p
C24 n14 vout1 1p
.ends sky_at_0879
