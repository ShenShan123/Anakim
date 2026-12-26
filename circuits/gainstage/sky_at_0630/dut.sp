* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0630 ib1 vdd vin1 vin2 vout1 vss
C1 n9 vout1 1p
C2 vout1 n10 1p
${prefix}3 n21 ib1 n13 vss ${nmos} ${width}
${prefix}4 ib1 ib1 n15 vss ${nmos} ${width}
${prefix}5 n15 ib1 vss vss ${nmos} ${width}
${prefix}6 n13 ib1 vss vss ${nmos} ${width}
${prefix}7 n10 ib1 n20 vss ${nmos} ${width}
${prefix}8 n18 ib1 n19 vss ${nmos} ${width}
${prefix}9 n20 ib1 vss vss ${nmos} ${width}
${prefix}10 n19 ib1 vss vss ${nmos} ${width}
${prefix}11 n9 n8 n10 vss ${nmos} ${width}
${prefix}12 n23 n23 vss vss ${nmos} ${width}
${prefix}13 n8 n8 n23 vss ${nmos} ${width}
${prefix}14 vout1 n10 vss vss ${nmos} ${width}
${prefix}15 n6 ib1 vss vss ${nmos} ${width}
${prefix}16 n16 n21 vdd vdd ${pmos} ${mir}
${prefix}17 n14 n21 vdd vdd ${pmos} ${mir}
${prefix}18 n12 n22 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n22 vdd vdd ${pmos} ${mir}
${prefix}20 n21 n21 n16 vdd ${pmos} ${mir}
${prefix}21 n17 n21 n14 vdd ${pmos} ${mir}
${prefix}22 n22 n18 n12 vdd ${pmos} ${mir}
${prefix}23 n9 n18 n11 vdd ${pmos} ${mir}
${prefix}24 n19 vin2 n17 vdd ${pmos} ${mir}
${prefix}25 n20 vin1 n17 vdd ${pmos} ${mir}
${prefix}26 n10 n6 n9 vdd ${pmos} ${mir}
${prefix}27 n6 n6 n7 vdd ${pmos} ${mir}
${prefix}28 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}29 n8 n21 vdd vdd ${pmos} ${mir}
${prefix}30 vout1 n9 vdd vdd ${pmos} ${mir}
R31 n22 n18 10k
.ends sky_at_0630
