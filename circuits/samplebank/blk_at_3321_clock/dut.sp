* Adapted from Analog Circuits SKY130. analogtobi_3321, clock. See docs/blocks.md.
.subckt blk_at_3321_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n8 n14 n11 vss ${nmos} ${width}
${prefix}3 n11 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n10 vss vss ${nmos} ${width}
${prefix}8 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 vdd n10 10k
${prefix}11 n10 n10 vss vss ${nmos} ${width}
${prefix}12 vin1 n15 n12 vss ${nmos} ${width}
${prefix}13 n13 n16 n14 vss ${nmos} ${width}
${prefix}14 n13 n15 vss vss ${nmos} ${width}
${prefix}15 n12 n16 vss vss ${nmos} ${width}
C16 n14 vout1 1p
C17 n13 n12 1p
${prefix}18 vss n6 n15 vss ${nmos} ${width}
${prefix}19 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}20 n6 vclk1 vss vss ${nmos} ${width}
${prefix}21 vdd n6 n15 vdd ${pmos} ${mir}
${prefix}22 vss n7 n16 vss ${nmos} ${width}
${prefix}23 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk2 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n16 vdd ${pmos} ${mir}
.ends blk_at_3321_clock
