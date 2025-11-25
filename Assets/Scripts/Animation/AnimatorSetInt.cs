using UnityEngine;
using System.Collections;

namespace Drone3
{
	[AddComponentMenu("Drone3/Animator/Animator Set Int")]
	[RequireComponent(typeof(Animator))]
	public class AnimatorSetInt : MonoBehaviour 
	{
		public string propertyName;

		public void SetInt(int value)
		{
			GetComponent<Animator>().SetInteger(propertyName, value);
		}

		public void Increase()
		{
			Animator animator = GetComponent<Animator>();
			animator.SetInteger(propertyName, animator.GetInteger(propertyName)+1);
		}
	}
}