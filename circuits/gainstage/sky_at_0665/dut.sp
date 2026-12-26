* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0665 ib1 vb1 vb2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n16 n13 vss vss ${nmos} ${width}
${prefix}3 n14 n12 n16 vss ${nmos} ${width}
${prefix}4 n12 n11 vss vss ${nmos} ${width}
${prefix}5 n11 n11 vss vss ${nmos} ${width}
${prefix}6 n13 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 vin1 vin1 n15 vss ${nmos} ${width}
${prefix}10 n8 vin1 n9 vdd ${pmos} ${mir}
${prefix}11 vss vss n9 vdd ${pmos} ${mir}
${prefix}12 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n11 vb2 n10 vdd ${pmos} ${mir}
${prefix}14 vss vin1 n10 vdd ${pmos} ${mir}
${prefix}15 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}16 n14 ib1 vdd vdd ${pmos} ${mir}
${prefix}17 n13 ib1 vdd vdd ${pmos} ${mir}
${prefix}18 n12 ib1 vdd vdd ${pmos} ${mir}
${prefix}19 n10 ib1 vdd vdd ${pmos} ${mir}
${prefix}20 n9 ib1 vdd vdd ${pmos} ${mir}
D21 vss vin1 external_d
.model external_d D is=1e-14 n=1 rs=1
R22 vb1 vin1 10k
.ends sky_at_0665
