* Adapted from Analog Circuits SKY130. analogtobi_0757, clock. See docs/blocks.md.
.subckt blk_at_0757_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 n19 n18 vss ${nmos} ${width}
${prefix}2 n18 n20 vss vss ${nmos} ${width}
${prefix}3 vout1 n15 vss vss ${nmos} ${width}
${prefix}4 n15 n10 vss vss ${nmos} ${width}
${prefix}5 n10 n10 vss vss ${nmos} ${width}
${prefix}6 n9 vb1 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n14 vss n13 n13 ${nmos} ${width}
${prefix}9 n12 n11 n13 n13 ${nmos} ${width}
${prefix}10 n16 n16 n10 n10 ${nmos} ${width}
${prefix}11 vdd n14 n15 vdd ${nmos} ${width}
${prefix}12 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}15 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n16 n9 vdd vdd ${pmos} ${mir}
R17 vin1 n18 10k
R18 n18 vout1 10k
R19 n14 n17 10k
C20 n11 vout1 1p
C21 n17 vout1 1p
${prefix}22 vss n7 n19 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}26 vss n8 n20 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_0757_clock
