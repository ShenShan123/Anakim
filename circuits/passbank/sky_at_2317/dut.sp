* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2317 ib1 vb1 vb2 vb3 vb4 vb5 vdd vin1 vout1 vref1 vss
${prefix}1 n21 n24 n14 n18 ${pmos} ${mir}
${prefix}2 n22 vref1 n14 n18 ${pmos} ${mir}
${prefix}3 n14 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n16 vb3 n20 vdd ${pmos} ${mir}
${prefix}5 n15 vb3 n19 vdd ${pmos} ${mir}
${prefix}6 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n22 vb2 vss vss ${nmos} ${width}
${prefix}9 n21 vb2 vss vss ${nmos} ${width}
${prefix}10 n16 n12 n22 vss ${nmos} ${width}
${prefix}11 n15 n12 n21 vss ${nmos} ${width}
${prefix}12 n26 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n26 vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 vb4 vss vss ${nmos} ${width}
${prefix}16 n11 vb4 vss vss ${nmos} ${width}
${prefix}17 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vb4 n13 vdd vdd ${pmos} ${mir}
R19 vb4 n11 10k
R20 vout1 vss 10k
R21 n25 vss 10k
R22 n24 vss 10k
R23 vout1 n24 10k
C24 vout1 n25 1p
${prefix}25 n23 n16 vss vss ${nmos} ${width}
${prefix}26 n19 n15 ib1 ib1 ${nmos} ${width}
${prefix}27 vdd n17 n23 vss ${nmos} ${width}
${prefix}28 n16 n16 vss vss ${nmos} ${width}
${prefix}29 vin1 n23 vout1 vout1 ${nmos} ${width}
${prefix}30 vss ib1 n23 vss ${pmos} ${mir}
${prefix}31 n23 n19 vdd vdd ${pmos} ${mir}
${prefix}32 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}33 n16 n15 n17 vdd ${pmos} ${mir}
${prefix}34 n17 vb5 vdd vdd ${pmos} ${mir}
.ends sky_at_2317
