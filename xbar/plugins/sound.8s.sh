#!/usr/bin/env bash
# vim: set nobackup nosmarttab softtabstop=0 noexpandtab:
# <xbar.title>Sound Device</xbar.title>
# <xbar.version>v1.2</xbar.version>
# <xbar.author>Garrett Heath Koller</xbar.author>
# <xbar.author.github>garrettheath4</xbar.author.github>
# <xbar.desc>Display icon representing the current sound output device.</xbar.desc>
#
# xbar script that displays icon representing the current sound output device.
# See: https://github.com/matryer/xbar
#
# Emoji codes can be found here:
# https://github.com/matryer/xbar/blob/main/pkg/plugins/emoji.go
# Friendlier (but less acurate) emoji codes can be found here:
# https://github.com/ikatyang/emoji-cheat-sheet/blob/master/README.md

# config: values should be 'yes' or 'no'
readonly SURROUNDING_PARENS=no
readonly SPEAKER_MIC_EMOJIS=no
readonly SPACE_BETWEEN_IO=no

# Add Homebrew to PATH (harmless if it's already there)
PATH="$PATH:/opt/homebrew/bin"

if ! command -v SwitchAudioSource >/dev/null; then
	echo :beer:
	echo '---'
	echo 'ERROR: SwitchAudioSource is not installed. Please install it with: brew install switchaudio-osx'
	echo "PATH = $PATH"
	exit 1
fi

output_name="$(SwitchAudioSource -c -f human -t output)"
input_name="$(SwitchAudioSource  -c -f human -t input)"

if [[ ($input_name == "$output_name" || ($input_name == 'MacBook '* && $output_name == 'MacBook '*)) && $input_name != 'USB Audio' ]]; then
	device_types='all'
else
	device_types='output input'
fi

echo_assuming_type () {
	# Usage: echo_assuming_type <expected: input|output> <actual: input|output> <:good_emoji:> [:bad_emoji:]
	local expected="$1"
	local actual="$2"
	local good_emoji="$3"
	local bad_emoji="${4:-:warning:}"
	if [ $# -lt 3 ]; then
		echo -n :warning:
	elif [ "$expected" == "$actual" ]; then
		echo -n "$good_emoji"
	else
		echo -n "$bad_emoji"
	fi
}

if [ "$SURROUNDING_PARENS" = yes ]; then
	echo -n '('
fi

for device_type in $device_types; do
	case "$device_type" in
		input)
			device_name="$input_name"
			if [ "$SPEAKER_MIC_EMOJIS" = yes ]; then
				echo -n :microphone:
			fi
			;;
		output|all)
			device_name="$output_name"
			if [ "$SPEAKER_MIC_EMOJIS" = yes ]; then
				echo -n :speaker:
			fi
			;;
	esac
	case "$device_name" in
		## Exact matches first
		# USB Audio (KVM)
		'LG Ultra HD' | 'USB Audio')
			# Input should not be "USB Audio" because a microphone is not connected to the KVM
			echo_assuming_type output "$device_type" :tv:
			;;
		'AirPlay')
			# Output only because AirPlay doesn't support input
			echo_assuming_type output "$device_type" :satellite:
			;;
		## Partial matches next (prefix or suffix)
		# Arctis Nova 7
		'Arctis'*)
			echo -n :headphones:
			;;
		# Mac mini Speakers
		'Mac mini'* | 'MacBook'*)
			echo -n :computer:
			;;
		## Internal (infix?) matches last
		# Garrett’s AirPods Pro G2
		*AirPods*)
			echo -n :ear:
			;;
		# HD Pro Webcam C920
		# iContact Camera Pro
		*Webcam* | *Camera*)
			echo -n :cinema:
			;;
		*)
			echo -n :wrench:
			;;
	esac
	if [ "$SPACE_BETWEEN_IO" = yes ]; then
		echo -n ' '
	fi
done

if [ "$SURROUNDING_PARENS" = yes ]; then
	echo -n ')'
fi

echo
echo '---'
echo "Output: $output_name"
echo "Input: $input_name"
