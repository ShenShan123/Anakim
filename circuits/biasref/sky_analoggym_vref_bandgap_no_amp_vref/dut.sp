* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_analoggym_vref_bandgap_no_amp_vref vdd vout1 vss
${prefix}1 n6 n31 vdd vdd ${pmos} ${mir}
${prefix}2 n4 n31 vdd vdd ${pmos} ${mir}
${prefix}3 n30 n31 vdd vdd ${pmos} ${mir}
${prefix}4 n31 n31 n4 n4 ${pmos} ${mir}
${prefix}5 n5 n31 n6 n6 ${pmos} ${mir}
${prefix}6 n34 n31 n30 n30 ${pmos} ${mir}
${prefix}7 n31 n5 n20 vss ${nmos} ${width}
${prefix}8 n5 n5 vss vss ${nmos} ${width}
R9 n19 n17 10k
R10 n20 n19 10k
R11 n17 vss 10k
C12 vdd n7 1p
${prefix}13 n7 n5 vss vss ${nmos} ${width}
${prefix}14 n31 n7 vss vss ${nmos} ${width}
${prefix}15 n29 n29 n34 n34 ${pmos} ${mir}
${prefix}16 vss vout1 n29 n29 ${pmos} ${mir}
${prefix}17 n27 n36 vout1 vss ${nmos} ${width}
${prefix}18 n23 n33 n27 vss ${nmos} ${width}
${prefix}19 vdd n34 n33 vss ${nmos} ${width}
Q20 n35 vout1 n25 external_npn
Q21 n36 vout1 n9 external_npn
R22 n25 n9 10k
R23 n9 n10 10k
R24 n10 vss 10k
${prefix}25 n32 vout1 vss vss ${nmos} ${width}
${prefix}26 n32 vout1 n8 n8 ${pmos} ${mir}
${prefix}27 n8 n8 n33 n33 ${pmos} ${mir}
${prefix}28 n35 n32 vss vss ${nmos} ${width}
${prefix}29 n21 n35 n33 n33 ${pmos} ${mir}
${prefix}30 n22 n35 n33 n33 ${pmos} ${mir}
${prefix}31 n35 n35 n21 n21 ${pmos} ${mir}
${prefix}32 n36 n35 n22 n22 ${pmos} ${mir}
${prefix}33 n23 n23 n24 n24 ${pmos} ${mir}
${prefix}34 n3 n23 n26 n26 ${pmos} ${mir}
${prefix}35 n24 n23 vdd vdd ${pmos} ${mir}
${prefix}36 n26 n23 vdd vdd ${pmos} ${mir}
R37 n13 vss 10k
R38 n18 n13 10k
R39 n15 n18 10k
R40 n14 n15 10k
R41 n11 n14 10k
R42 n16 n11 10k
R43 n12 n16 10k
R44 n28 n12 10k
R45 vout1 n28 10k
C46 n36 vss 1p
.model external_npn npn is=1e-15 bf=100 eg=1.11 xti=3
.ends sky_analoggym_vref_bandgap_no_amp_vref
