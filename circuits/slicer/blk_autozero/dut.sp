* Adapted from Analog Circuits SKY130. analogtobi_0749, core. See docs/blocks.md.
* Sample the reference with inverter feedback during reset. Compare the input during track.
.subckt blk_autozero vclk1 vclk2 vref1 vdd vin1 vout1 vss
C1 n8 n7 1p
C2 vout1 vss 1p
${prefix}3 n7 vclk1 vin1 vss ${nmos} ${width} M=4
${prefix}4 vout1 vclk2 n8 vss ${nmos} ${width} M=4
${prefix}5 vout1 n8 vss vss ${nmos} ${width} M=4
${prefix}6 n7 vclk2 vref1 vss ${nmos} ${width} M=4
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir} M=4
${prefix}8 n7 vclk2 vin1 vdd ${pmos} ${mir} M=4
${prefix}9 n7 vclk1 vref1 vdd ${pmos} ${mir} M=4
${prefix}10 vout1 vclk1 n8 vdd ${pmos} ${mir} M=4
.ends blk_autozero
