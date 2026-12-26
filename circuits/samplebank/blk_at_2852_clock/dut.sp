* Adapted from Analog Circuits SKY130. analogtobi_2852, clock. See docs/blocks.md.
.subckt blk_at_2852_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n11 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 n11 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n9 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n18 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n18 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
R14 vdd n10 10k
${prefix}15 n17 n10 vss vss ${nmos} ${width}
${prefix}16 n10 n10 vss vss ${nmos} ${width}
${prefix}17 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}18 n10 n17 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 n19 n11 vss ${nmos} ${width}
${prefix}20 n11 n20 n12 vss ${nmos} ${width}
C21 n12 vout1 1p
C22 n11 vss 1p
${prefix}23 vss n7 n19 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}27 vss n8 n20 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_2852_clock
