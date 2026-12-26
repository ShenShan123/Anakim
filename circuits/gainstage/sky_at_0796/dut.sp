* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0796 ib1 ib2 vb1 vb2 vb3 vb4 vb5 vb6 vdd vin1 vout1 vss
R1 n18 vout1 10k
R2 vin1 n18 10k
R3 n21 n22 10k
C4 n18 vout1 1p
C5 vin1 n22 1p
C6 vin1 n18 1p
C7 n21 n18 1p
C8 vout1 n22 1p
${prefix}9 n20 n18 ib1 vss ${nmos} ${width}
${prefix}10 n12 vss ib1 vss ${nmos} ${width}
${prefix}11 n21 vb2 n14 vss ${nmos} ${width}
${prefix}12 n19 vb2 n15 vss ${nmos} ${width}
${prefix}13 n24 n22 ib2 vss ${nmos} ${width}
${prefix}14 n13 vss ib2 vss ${nmos} ${width}
${prefix}15 n14 n19 vss vss ${nmos} ${width}
${prefix}16 n15 n19 vss vss ${nmos} ${width}
${prefix}17 vout1 vb5 n16 vss ${nmos} ${width}
${prefix}18 n23 vb5 n17 vss ${nmos} ${width}
${prefix}19 n16 n23 vss vss ${nmos} ${width}
${prefix}20 n17 n23 vss vss ${nmos} ${width}
${prefix}21 n20 vb3 vdd vdd ${pmos} ${mir}
${prefix}22 n12 vb3 vdd vdd ${pmos} ${mir}
${prefix}23 n21 vb1 n20 vdd ${pmos} ${mir}
${prefix}24 n19 vb1 n12 vdd ${pmos} ${mir}
${prefix}25 n24 vb6 vdd vdd ${pmos} ${mir}
${prefix}26 n13 vb6 vdd vdd ${pmos} ${mir}
${prefix}27 vout1 vb4 n24 vdd ${pmos} ${mir}
${prefix}28 n23 vb4 n13 vdd ${pmos} ${mir}
.ends sky_at_0796
