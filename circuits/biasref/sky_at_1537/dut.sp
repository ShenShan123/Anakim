* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1537 vb1 vb2 vdd vout1 vss
Q1 n13 n13 vss external_npn
Q2 n12 n12 vss external_npn
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n13 vss vss ${nmos} ${width}
${prefix}5 n10 n12 n9 vss ${nmos} ${width}
${prefix}6 n8 n11 n9 vss ${nmos} ${width}
${prefix}7 n9 n6 vss vss ${nmos} ${width}
${prefix}8 n13 n8 vdd vdd ${pmos} ${mir}
${prefix}9 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n6 vss vss ${nmos} ${width}
${prefix}13 n6 n6 vss vss ${nmos} ${width}
${prefix}14 n14 n7 vss vss ${nmos} ${width}
${prefix}15 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 n6 n14 vdd vdd ${pmos} ${mir}
${prefix}17 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}18 vb2 n7 vss vss ${nmos} ${width}
${prefix}19 n7 n7 vss vss ${nmos} ${width}
${prefix}20 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vb2 vdd vdd ${pmos} ${mir}
R22 vout1 n12 10k
R23 vout1 n11 10k
R24 n11 n13 10k
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_at_1537
