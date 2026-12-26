* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2452 vb1 vb2 vb3 vb4 vb5 vb6 vin1 vout1 vref1 vss
${prefix}1 n15 vb1 n26 vin1 ${pmos} ${mir}
${prefix}2 n18 vb1 n25 vin1 ${pmos} ${mir}
${prefix}3 n11 vb1 n24 vin1 ${pmos} ${mir}
${prefix}4 n28 vb1 n23 vin1 ${pmos} ${mir}
${prefix}5 n26 n15 vin1 vin1 ${pmos} ${mir}
${prefix}6 n25 n18 vin1 vin1 ${pmos} ${mir}
${prefix}7 n24 n15 vin1 vin1 ${pmos} ${mir}
${prefix}8 n23 n18 vin1 vin1 ${pmos} ${mir}
${prefix}9 n11 n12 n22 vss ${nmos} ${width}
${prefix}10 n28 n12 n21 vss ${nmos} ${width}
${prefix}11 n18 n27 n16 vss ${nmos} ${width}
${prefix}12 n15 vref1 n16 vss ${nmos} ${width}
${prefix}13 n16 vb2 vss vss ${nmos} ${width}
${prefix}14 n22 n11 vss vss ${nmos} ${width}
${prefix}15 n21 n11 vss vss ${nmos} ${width}
${prefix}16 n29 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n29 vss ${nmos} ${width}
${prefix}18 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}19 n13 vb3 vss vss ${nmos} ${width}
${prefix}20 n10 vb3 vss vss ${nmos} ${width}
${prefix}21 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}22 vb3 n13 vin1 vin1 ${pmos} ${mir}
R23 vb3 n10 10k
${prefix}24 vout1 n25 vin1 vin1 ${pmos} ${mir}
${prefix}25 n25 n23 vin1 vin1 ${pmos} ${mir}
${prefix}26 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}27 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}28 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}29 n16 n17 vin1 vin1 ${pmos} ${mir}
${prefix}30 n14 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}31 n25 n14 vss vss ${nmos} ${width}
${prefix}32 n23 n28 vss vss ${nmos} ${width}
${prefix}33 n19 vb5 vss vss ${nmos} ${width}
${prefix}34 n17 vb6 n19 vss ${nmos} ${width}
${prefix}35 n20 n16 n19 vss ${nmos} ${width}
${prefix}36 n16 n28 vss vss ${nmos} ${width}
${prefix}37 n14 n14 vss vss ${nmos} ${width}
${prefix}38 n14 n28 vss vss ${nmos} ${width}
C39 vout1 n27 1p
C40 vout1 n28 1p
C41 n28 n16 1p
R42 n27 vss 10k
R43 vout1 n27 10k
.ends sky_at_2452
