* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2461 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n13 n11 vin1 vin1 ${pmos} ${mir}
${prefix}2 n12 n11 vin1 vin1 ${pmos} ${mir}
${prefix}3 n30 vb1 n13 vin1 ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vin1 ${pmos} ${mir}
${prefix}5 n16 vref1 n17 n23 ${pmos} ${mir}
${prefix}6 n18 n29 n17 n23 ${pmos} ${mir}
${prefix}7 n17 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}8 n24 n16 vss vss ${nmos} ${width}
${prefix}9 n25 n18 vss vss ${nmos} ${width}
${prefix}10 n26 n16 vss vss ${nmos} ${width}
${prefix}11 n22 n18 vss vss ${nmos} ${width}
${prefix}12 n30 n14 n24 vss ${nmos} ${width}
${prefix}13 n11 n14 n25 vss ${nmos} ${width}
${prefix}14 n16 n14 n26 vss ${nmos} ${width}
${prefix}15 n18 n14 n22 vss ${nmos} ${width}
${prefix}16 n31 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n31 vss ${nmos} ${width}
${prefix}18 n14 n15 vin1 vin1 ${pmos} ${mir}
${prefix}19 n15 vb3 vss vss ${nmos} ${width}
${prefix}20 n10 vb3 vss vss ${nmos} ${width}
${prefix}21 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}22 vb3 n15 vin1 vin1 ${pmos} ${mir}
R23 vb3 n10 10k
${prefix}24 vout1 n28 vin1 vin1 ${pmos} ${mir}
${prefix}25 n28 n27 vin1 vin1 ${pmos} ${mir}
${prefix}26 n27 n27 vin1 vin1 ${pmos} ${mir}
${prefix}27 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}28 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}29 n19 n20 vin1 vin1 ${pmos} ${mir}
${prefix}30 n16 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}31 n28 n16 vss vss ${nmos} ${width}
${prefix}32 n27 n30 vss vss ${nmos} ${width}
${prefix}33 n21 vb5 vss vss ${nmos} ${width}
${prefix}34 n20 vb6 n21 vss ${nmos} ${width}
${prefix}35 n22 n19 n21 vss ${nmos} ${width}
${prefix}36 n19 n30 vss vss ${nmos} ${width}
${prefix}37 n16 n16 vss vss ${nmos} ${width}
${prefix}38 n16 n30 vss vss ${nmos} ${width}
C39 vout1 n29 1p
C40 vout1 n30 1p
C41 n30 n19 1p
R42 n29 vss 10k
R43 vout1 n29 10k
.ends sky_at_2461
