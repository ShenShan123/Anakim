* Adapted from Analog Circuits SKY130. analogtobi_0725, core. See docs/blocks.md.
.subckt blk_at_0725 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n8 n6 vss vss ${nmos} ${width}
${prefix}2 vout1 n10 n8 vss ${nmos} ${width}
${prefix}3 vout2 n10 n7 vss ${nmos} ${width}
${prefix}4 n7 n6 vss vss ${nmos} ${width}
${prefix}5 vout2 n9 vin2 vdd ${pmos} ${mir}
${prefix}6 vout1 n9 vin1 vdd ${pmos} ${mir}
R7 n6 vout2 10k
R8 vout1 n6 10k
R9 vdd vin2 10k
R10 vdd vin1 10k
C11 vout2 vss 1p
C12 vout1 vss 1p
.ends blk_at_0725
