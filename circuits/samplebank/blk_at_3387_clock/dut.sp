* Adapted from Analog Circuits SKY130. analogtobi_3387, clock. See docs/blocks.md.
.subckt blk_at_3387_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n12 n19 n13 vss ${nmos} ${width}
${prefix}3 n13 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n10 vss vss ${nmos} ${width}
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n20 n11 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n10 n20 vdd vdd ${pmos} ${mir}
${prefix}13 n20 n20 vdd vdd ${pmos} ${mir}
R14 n9 vss 10k
R15 vdd n11 10k
${prefix}16 n11 n11 n9 vss ${nmos} ${width}
${prefix}17 vin1 n21 n17 vss ${nmos} ${width}
${prefix}18 n18 n22 n19 vss ${nmos} ${width}
${prefix}19 n18 n21 vss vss ${nmos} ${width}
${prefix}20 n17 n22 vss vss ${nmos} ${width}
C21 n19 vout1 1p
C22 n18 n17 1p
${prefix}23 vss n7 n21 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n21 vdd ${pmos} ${mir}
${prefix}27 vss n8 n22 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n22 vdd ${pmos} ${mir}
.ends blk_at_3387_clock
