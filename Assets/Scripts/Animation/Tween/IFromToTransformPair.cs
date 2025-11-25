using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace Drone3
{
	public interface IFromToTransformPair
	{
		Transform From { get; }
		Transform To { get; }
	}
}