* Adapted from Analog Circuits SKY130. analogtobi_3429, clock. See docs/blocks.md.
.subckt blk_at_3429_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n19 n11 n14 ${pmos} ${mir}
${prefix}2 n12 vss n11 n14 ${pmos} ${mir}
${prefix}3 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n8 n10 vss vss ${nmos} ${width}
${prefix}12 n10 n8 vdd vdd ${pmos} ${mir}
R13 vdd n10 10k
R14 vdd n8 10k
${prefix}15 vin1 n20 n17 vss ${nmos} ${width}
${prefix}16 n18 n21 n19 vss ${nmos} ${width}
${prefix}17 n18 n20 vss vss ${nmos} ${width}
${prefix}18 n17 n21 vss vss ${nmos} ${width}
C19 n19 vout1 1p
C20 n18 n17 1p
${prefix}21 vss n6 n20 vss ${nmos} ${width}
${prefix}22 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n6 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n6 n20 vdd ${pmos} ${mir}
${prefix}25 vss n7 n21 vss ${nmos} ${width}
${prefix}26 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n21 vdd ${pmos} ${mir}
.ends blk_at_3429_clock
