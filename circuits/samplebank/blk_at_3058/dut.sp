* Adapted from Analog Circuits SKY130. analogtobi_3058, core. See docs/blocks.md.
.subckt blk_at_3058 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n10 vss vss ${nmos} ${width}
${prefix}3 vout1 n10 n6 n11 ${pmos} ${mir}
${prefix}4 n10 vss n6 n11 ${pmos} ${mir}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n8 vss vss ${nmos} ${width}
${prefix}7 n7 n7 vdd vdd ${pmos} ${mir}
R8 vdd n8 10k
${prefix}9 n8 n8 vss vss ${nmos} ${width}
${prefix}10 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}11 n9 vclk2 n10 vss ${nmos} ${width}
C12 n10 vout1 1p
C13 n9 vss 1p
.ends blk_at_3058
