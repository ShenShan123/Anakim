* Adapted from Analog Circuits SKY130. analogtobi_2918, clock. See docs/blocks.md.
.subckt blk_at_2918_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 n12 n16 ${pmos} ${mir}
${prefix}2 n14 vss n12 n16 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n14 n15 n17 vss ${nmos} ${width}
${prefix}6 n18 n14 vss vss ${nmos} ${width}
${prefix}7 n17 n14 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n11 vdd vdd ${pmos} ${mir}
R12 vb2 vss 10k
${prefix}13 n11 n13 vb2 vss ${nmos} ${width}
${prefix}14 n13 vb2 vss vss ${nmos} ${width}
${prefix}15 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n19 n12 vss ${nmos} ${width}
${prefix}18 n12 n20 n13 vss ${nmos} ${width}
C19 n13 vout1 1p
C20 n12 vss 1p
${prefix}21 vss n8 n19 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}25 vss n9 n20 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2918_clock
